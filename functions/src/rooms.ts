import { getFirestore, type DocumentReference, type Transaction } from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';
import {
  CATEGORIES,
  COUNTDOWN_MS,
  LANGUAGES,
  MAX_PLAYERS_LIMIT,
  MIN_PLAYERS,
  QUESTION_COUNTS,
  QUESTION_DURATION_MS,
  REVEAL_MS,
  ROOM_TTL_MS,
} from './config';
import {
  canAcceptAnswer,
  generateCode,
  isAdvanceDue,
  msUntilDue,
  nextHost,
  normalizeCode,
  pointsFor,
  rankMembers,
  responseTime,
  toPublic,
} from './domain/logic';
import { loadBank, pickQuestions } from './domain/questions';
import type { Answer, Member, PrivateQuestion, Reveal, Room } from './domain/types';

/** Clock used by every handler; tests can replace it. */
export const clock = { now: () => Date.now() };

const db = () => getFirestore();
const roomRef = (id: string) => db().collection('rooms').doc(id) as DocumentReference<Room>;
const memberRef = (roomId: string, uid: string) =>
  roomRef(roomId).collection('members').doc(uid) as DocumentReference<Member>;
const privateRef = (roomId: string) =>
  roomRef(roomId).collection('private').doc('match') as DocumentReference<{
    questions: PrivateQuestion[];
  }>;
const answerRef = (roomId: string, round: number, uid: string) =>
  roomRef(roomId).collection('answers').doc(`${round}_${uid}`) as DocumentReference<Answer>;

/** Error with a stable `reason` the client maps to a message. */
function fail(
  code: 'not-found' | 'failed-precondition' | 'invalid-argument' | 'permission-denied',
  reason: string,
): never {
  throw new HttpsError(code, reason, { reason });
}

function requireString(v: unknown, name: string): string {
  if (typeof v !== 'string' || v.length === 0 || v.length > 128) fail('invalid-argument', `bad-${name}`);
  return v;
}

async function profileOf(uid: string) {
  const snap = await db().collection('users').doc(uid).get();
  const d = snap.data() ?? {};
  return {
    displayName: typeof d.displayName === 'string' ? d.displayName : 'Player',
    avatarKey: typeof d.avatarKey === 'string' ? d.avatarKey : 'slash',
  };
}

function newMember(uid: string, profile: { displayName: string; avatarKey: string }, now: number, ready: boolean): Member {
  return {
    uid,
    displayName: profile.displayName,
    avatarKey: profile.avatarKey,
    joinedAt: now,
    ready,
    score: 0,
    correctCount: 0,
    totalResponseMs: 0,
    answeredRound: -1,
  };
}

// ---------------------------------------------------------------- create/join

export async function createRoom(uid: string, data: Record<string, unknown>) {
  const questionCount = Number(data.questionCount ?? 10);
  if (!(QUESTION_COUNTS as readonly number[]).includes(questionCount)) fail('invalid-argument', 'bad-question-count');
  const maxPlayers = Number(data.maxPlayers ?? 6);
  if (!Number.isInteger(maxPlayers) || maxPlayers < MIN_PLAYERS || maxPlayers > MAX_PLAYERS_LIMIT) {
    fail('invalid-argument', 'bad-max-players');
  }
  const category = data.category ?? null;
  if (category !== null && !(CATEGORIES as readonly string[]).includes(category as string)) {
    fail('invalid-argument', 'bad-category');
  }
  const languageCode = String(data.languageCode ?? 'en');
  if (!(LANGUAGES as readonly string[]).includes(languageCode)) fail('invalid-argument', 'bad-language');

  const profile = await profileOf(uid);
  const now = clock.now();
  const ref = db().collection('rooms').doc() as DocumentReference<Room>;

  for (let attempt = 0; attempt < 8; attempt++) {
    const code = generateCode();
    const codeRef = db().collection('roomCodes').doc(code);
    const created = await db().runTransaction(async (tx) => {
      const existing = await tx.get(codeRef);
      if (existing.exists && (existing.data()?.expiresAt ?? 0) > now) return false;
      const room: Room = {
        code,
        hostUid: uid,
        phase: 'lobby',
        stateVersion: 1,
        languageCode,
        settings: {
          questionCount,
          category: category as string | null,
          maxPlayers,
          questionDurationMs: QUESTION_DURATION_MS,
          revealMs: REVEAL_MS,
          countdownMs: COUNTDOWN_MS,
        },
        memberCount: 1,
        createdAt: now,
        expiresAt: now + ROOM_TTL_MS,
        round: -1,
        roundCount: questionCount,
        question: null,
        questionStartedAt: null,
        deadline: null,
        phaseEndsAt: null,
        answeredCount: 0,
        reveal: null,
        standings: null,
      };
      tx.set(codeRef, { roomId: ref.id, expiresAt: room.expiresAt });
      tx.set(ref, room);
      tx.set(memberRef(ref.id, uid), newMember(uid, profile, now, true));
      return true;
    });
    if (created) return { roomId: ref.id, code, serverTime: clock.now() };
  }
  throw new HttpsError('unavailable', 'code-collision', { reason: 'code-collision' });
}

export async function joinRoom(uid: string, data: Record<string, unknown>) {
  const code = normalizeCode(data.code);
  if (code === null) fail('not-found', 'room-not-found');
  const codeSnap = await db().collection('roomCodes').doc(code).get();
  if (!codeSnap.exists) fail('not-found', 'room-not-found');
  const roomId = String(codeSnap.data()!.roomId);
  const profile = await profileOf(uid);

  await db().runTransaction(async (tx) => {
    const now = clock.now();
    const roomSnap = await tx.get(roomRef(roomId));
    const room = roomSnap.data();
    if (!room) fail('not-found', 'room-not-found');
    if (room.expiresAt <= now) fail('failed-precondition', 'room-expired');
    const me = await tx.get(memberRef(roomId, uid));
    if (me.exists) return; // already in: idempotent
    if (room.phase !== 'lobby') fail('failed-precondition', 'already-started');
    if (room.memberCount >= room.settings.maxPlayers) fail('failed-precondition', 'room-full');
    tx.set(memberRef(roomId, uid), newMember(uid, profile, now, false));
    tx.update(roomRef(roomId), {
      memberCount: room.memberCount + 1,
      stateVersion: room.stateVersion + 1,
    });
  });
  return { roomId, code, serverTime: clock.now() };
}

// ---------------------------------------------------------------- lobby

export async function setReady(uid: string, data: Record<string, unknown>) {
  const roomId = requireString(data.roomId, 'room');
  const ready = data.ready === true;
  await db().runTransaction(async (tx) => {
    const room = (await tx.get(roomRef(roomId))).data();
    if (!room) fail('not-found', 'room-not-found');
    const me = await tx.get(memberRef(roomId, uid));
    if (!me.exists) fail('permission-denied', 'not-a-member');
    if (room.phase !== 'lobby') fail('failed-precondition', 'wrong-phase');
    tx.update(memberRef(roomId, uid), { ready });
  });
  return { serverTime: clock.now() };
}

export async function startMatch(uid: string, data: Record<string, unknown>) {
  const roomId = requireString(data.roomId, 'room');
  await db().runTransaction(async (tx) => {
    const room = (await tx.get(roomRef(roomId))).data();
    if (!room) fail('not-found', 'room-not-found');
    if (room.hostUid !== uid) fail('permission-denied', 'not-host');
    if (room.phase !== 'lobby') fail('failed-precondition', 'wrong-phase');
    const members = (await tx.get(roomRef(roomId).collection('members'))).docs.map(
      (d) => d.data() as Member,
    );
    if (members.length < MIN_PLAYERS) fail('failed-precondition', 'too-few-players');
    if (members.some((m) => m.uid !== room.hostUid && !m.ready)) fail('failed-precondition', 'not-ready');

    const questions = pickQuestions(loadBank(room.languageCode), room.settings.questionCount, room.settings.category);
    if (questions.length === 0) fail('failed-precondition', 'no-questions');
    const now = clock.now();
    tx.set(privateRef(roomId), { questions });
    for (const m of members) {
      tx.update(memberRef(roomId, m.uid), { score: 0, correctCount: 0, totalResponseMs: 0, answeredRound: -1 });
    }
    tx.update(roomRef(roomId), {
      phase: 'countdown',
      stateVersion: room.stateVersion + 1,
      round: -1,
      roundCount: questions.length,
      phaseEndsAt: now + room.settings.countdownMs,
      question: null,
      reveal: null,
      standings: null,
      answeredCount: 0,
      memberCount: members.length,
    });
  });
  return { serverTime: clock.now() };
}

// ---------------------------------------------------------------- transitions

interface RoundContext {
  room: Room;
  members: Member[];
  questions: PrivateQuestion[];
  answers: Answer[];
}

/** Reads everything a transition might need. All reads before writes. */
async function readContext(tx: Transaction, roomId: string, room: Room): Promise<RoundContext> {
  const [membersSnap, privateSnap, answersSnap] = await Promise.all([
    tx.get(roomRef(roomId).collection('members')),
    tx.get(privateRef(roomId)),
    room.round >= 0
      ? tx.get(roomRef(roomId).collection('answers').where('round', '==', room.round))
      : Promise.resolve(null),
  ]);
  return {
    room,
    members: membersSnap.docs.map((d) => d.data() as Member),
    questions: privateSnap.data()?.questions ?? [],
    answers: answersSnap ? answersSnap.docs.map((d) => d.data() as Answer) : [],
  };
}

function writeQuestion(tx: Transaction, roomId: string, ctx: RoundContext, index: number, now: number) {
  const q = ctx.questions[index];
  tx.update(roomRef(roomId), {
    phase: 'question',
    stateVersion: ctx.room.stateVersion + 1,
    round: index,
    question: toPublic(q),
    questionStartedAt: now,
    deadline: now + ctx.room.settings.questionDurationMs,
    phaseEndsAt: null,
    answeredCount: 0,
    reveal: null,
  });
}

function writeReveal(tx: Transaction, roomId: string, ctx: RoundContext, now: number) {
  const q = ctx.questions[ctx.room.round];
  const byUid = new Map(ctx.answers.map((a) => [a.uid, a]));
  const results: Reveal['results'] = {};
  let correctCount = 0;
  for (const m of ctx.members) {
    const a = byUid.get(m.uid);
    results[m.uid] = { optionIndex: a?.optionIndex ?? null, correct: a?.correct ?? false, points: a?.points ?? 0 };
    if (a?.correct) correctCount++;
    tx.update(memberRef(roomId, m.uid), {
      score: m.score + (a?.points ?? 0),
      correctCount: m.correctCount + (a?.correct ? 1 : 0),
      // Unanswered rounds count as the full duration for tie-breaks.
      totalResponseMs: m.totalResponseMs + (a?.responseMs ?? ctx.room.settings.questionDurationMs),
    });
  }
  const reveal: Reveal = { correctIndex: q.correctIndex, explanation: q.explanation, correctCount, results };
  tx.update(roomRef(roomId), {
    phase: 'reveal',
    stateVersion: ctx.room.stateVersion + 1,
    reveal,
    phaseEndsAt: now + ctx.room.settings.revealMs,
  });
}

function writeFinish(tx: Transaction, roomId: string, ctx: RoundContext) {
  // Member scores were already updated at each reveal.
  tx.update(roomRef(roomId), {
    phase: 'finished',
    stateVersion: ctx.room.stateVersion + 1,
    standings: rankMembers(ctx.members),
    phaseEndsAt: null,
    question: null,
  });
}

/** Applies the due transition, if any. Returns whether the room changed. */
function applyDue(tx: Transaction, roomId: string, ctx: RoundContext, now: number): boolean {
  const room = ctx.room;
  if (!isAdvanceDue(room, now)) return false;
  if (room.phase === 'countdown') writeQuestion(tx, roomId, ctx, 0, now);
  else if (room.phase === 'question') writeReveal(tx, roomId, ctx, now);
  else if (room.phase === 'reveal') {
    if (room.round + 1 < room.roundCount) writeQuestion(tx, roomId, ctx, room.round + 1, now);
    else writeFinish(tx, roomId, ctx);
  }
  return true;
}

/**
 * Any member may ask the server to move on once a deadline has passed. The
 * expected version makes concurrent requests safe: only one applies.
 */
export async function advanceRound(uid: string, data: Record<string, unknown>) {
  const roomId = requireString(data.roomId, 'room');
  const expected = Number(data.expectedVersion);
  const result = await db().runTransaction(async (tx) => {
    const room = (await tx.get(roomRef(roomId))).data();
    if (!room) fail('not-found', 'room-not-found');
    if (!(await tx.get(memberRef(roomId, uid))).exists) fail('permission-denied', 'not-a-member');
    const now = clock.now();
    if (room.stateVersion !== expected) return { advanced: false, retryAfterMs: null };
    if (!isAdvanceDue(room, now)) return { advanced: false, retryAfterMs: msUntilDue(room, now) };
    const ctx = await readContext(tx, roomId, room);
    return { advanced: applyDue(tx, roomId, ctx, now), retryAfterMs: null };
  });
  return { ...result, serverTime: clock.now() };
}

// ---------------------------------------------------------------- answers

export async function submitAnswer(uid: string, data: Record<string, unknown>) {
  const roomId = requireString(data.roomId, 'room');
  const round = Number(data.round);
  const optionIndex = Number(data.optionIndex);
  const clientElapsedMs = Number(data.clientElapsedMs);
  const clientActionId = requireString(data.clientActionId, 'action');
  if (!Number.isInteger(round) || !Number.isInteger(optionIndex) || optionIndex < 0 || optionIndex > 3) {
    fail('invalid-argument', 'bad-answer');
  }

  await db().runTransaction(async (tx) => {
    const room = (await tx.get(roomRef(roomId))).data();
    if (!room) fail('not-found', 'room-not-found');
    const existing = await tx.get(answerRef(roomId, round, uid));
    if (existing.exists) return; // retry of an accepted answer: idempotent
    const me = (await tx.get(memberRef(roomId, uid))).data();
    if (!me) fail('permission-denied', 'not-a-member');
    const now = clock.now();
    if (!canAcceptAnswer(room, round, now)) fail('failed-precondition', 'late-submission');

    const ctx = await readContext(tx, roomId, room);
    const q = ctx.questions[round];
    const limit = room.settings.questionDurationMs;
    const responseMs = responseTime(clientElapsedMs, now - (room.questionStartedAt ?? now), limit);
    const correct = optionIndex === q.correctIndex;
    const answer: Answer = {
      uid,
      round,
      optionIndex,
      correct,
      points: pointsFor(correct, responseMs, limit),
      responseMs,
      clientActionId,
      submittedAt: now,
    };
    tx.set(answerRef(roomId, round, uid), answer);
    tx.update(memberRef(roomId, uid), { answeredRound: round });

    const answered = room.answeredCount + 1;
    if (answered >= ctx.members.length) {
      // Everyone answered: reveal now instead of waiting for the deadline.
      writeReveal(tx, roomId, { ...ctx, answers: [...ctx.answers, answer] }, now);
    } else {
      tx.update(roomRef(roomId), { answeredCount: answered });
    }
  });
  return { accepted: true, serverTime: clock.now() };
}

// ---------------------------------------------------------------- leave/rematch

export async function leaveRoom(uid: string, data: Record<string, unknown>) {
  const roomId = requireString(data.roomId, 'room');
  await db().runTransaction(async (tx) => {
    const room = (await tx.get(roomRef(roomId))).data();
    if (!room) return;
    const meSnap = await tx.get(memberRef(roomId, uid));
    if (!meSnap.exists) return;
    const ctx = await readContext(tx, roomId, room);
    const remaining = ctx.members.filter((m) => m.uid !== uid);

    tx.delete(memberRef(roomId, uid));
    if (remaining.length === 0) {
      tx.delete(roomRef(roomId));
      tx.delete(db().collection('roomCodes').doc(room.code));
      return;
    }
    const update: Partial<Room> = {
      memberCount: remaining.length,
      stateVersion: room.stateVersion + 1,
    };
    if (room.hostUid === uid) update.hostUid = nextHost(ctx.members, uid)!;

    const answeredByOthers = ctx.answers.filter((a) => a.uid !== uid).length;
    if (room.phase === 'question' && answeredByOthers >= remaining.length) {
      // The leaver was the last one we were waiting for.
      const now = clock.now();
      writeReveal(tx, roomId, {
        room: { ...room, ...update, stateVersion: room.stateVersion },
        members: remaining,
        questions: ctx.questions,
        answers: ctx.answers.filter((a) => a.uid !== uid),
      }, now);
      if (update.hostUid) tx.update(roomRef(roomId), { hostUid: update.hostUid, memberCount: remaining.length });
      else tx.update(roomRef(roomId), { memberCount: remaining.length });
    } else {
      tx.update(roomRef(roomId), update);
    }
  });
  return { serverTime: clock.now() };
}

export async function rematch(uid: string, data: Record<string, unknown>) {
  const roomId = requireString(data.roomId, 'room');
  await db().runTransaction(async (tx) => {
    const room = (await tx.get(roomRef(roomId))).data();
    if (!room) fail('not-found', 'room-not-found');
    if (room.hostUid !== uid) fail('permission-denied', 'not-host');
    if (room.phase !== 'finished') fail('failed-precondition', 'wrong-phase');
    const members = (await tx.get(roomRef(roomId).collection('members'))).docs.map((d) => d.data() as Member);
    for (const m of members) {
      tx.update(memberRef(roomId, m.uid), {
        ready: m.uid === room.hostUid,
        score: 0,
        correctCount: 0,
        totalResponseMs: 0,
        answeredRound: -1,
      });
    }
    const now = clock.now();
    tx.update(roomRef(roomId), {
      phase: 'lobby',
      stateVersion: room.stateVersion + 1,
      round: -1,
      question: null,
      reveal: null,
      standings: null,
      phaseEndsAt: null,
      deadline: null,
      questionStartedAt: null,
      answeredCount: 0,
      expiresAt: now + ROOM_TTL_MS,
    });
    tx.update(db().collection('roomCodes').doc(room.code), { expiresAt: now + ROOM_TTL_MS });
  });
  return { serverTime: clock.now() };
}

// ---------------------------------------------------------------- cleanup

/** Deletes expired rooms with their subcollections and codes. */
export async function cleanupExpiredRooms(now = clock.now()) {
  const expired = await db().collection('rooms').where('expiresAt', '<=', now).limit(200).get();
  for (const doc of expired.docs) {
    const code = (doc.data() as Room).code;
    await db().recursiveDelete(doc.ref);
    await db().collection('roomCodes').doc(code).delete();
  }
  return expired.size;
}
