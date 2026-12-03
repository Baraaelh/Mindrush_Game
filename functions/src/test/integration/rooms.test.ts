/**
 * End-to-end tests against the Auth, Firestore and Functions emulators.
 * Run with `npm run test:emulator` (timers are shortened by
 * MINDRUSH_FAST_TIMERS=1).
 */
import assert from 'node:assert/strict';
import { after, before, describe, test } from 'node:test';
import { initializeApp as initClient, deleteApp, type FirebaseApp } from 'firebase/app';
import { connectAuthEmulator, getAuth, signInAnonymously } from 'firebase/auth';
import { connectFunctionsEmulator, getFunctions, httpsCallable } from 'firebase/functions';
import { initializeApp as initAdmin } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { REGION } from '../../config';

const PROJECT = 'demo-mindrush';
initAdmin({ projectId: PROJECT });
const db = getFirestore();
const apps: FirebaseApp[] = [];
let counter = 0;

interface Player {
  uid: string;
  call: <T = any>(name: string, data?: Record<string, unknown>) => Promise<T>;
}

async function player(displayName: string): Promise<Player> {
  const app = initClient({ apiKey: 'demo-key', projectId: PROJECT, appId: 'demo' }, `p${counter++}`);
  apps.push(app);
  const auth = getAuth(app);
  connectAuthEmulator(auth, 'http://127.0.0.1:9099', { disableWarnings: true });
  const { user } = await signInAnonymously(auth);
  await db.collection('users').doc(user.uid).set({ displayName, avatarKey: 'wave' });
  const fns = getFunctions(app, REGION);
  connectFunctionsEmulator(fns, '127.0.0.1', 5001);
  return {
    uid: user.uid,
    call: async (name, data = {}) => (await httpsCallable(fns, name)(data)).data as any,
  };
}

/** Expects a callable to fail with the given reason. */
async function rejects(p: Promise<unknown>, reason: string) {
  await assert.rejects(p, (e: any) => {
    assert.equal(e?.details?.reason, reason, `expected ${reason}, got ${e?.details?.reason ?? e}`);
    return true;
  });
}

const room = async (id: string) => (await db.collection('rooms').doc(id).get()).data() as any;
const members = async (id: string) =>
  (await db.collection('rooms').doc(id).collection('members').get()).docs.map((d) => d.data() as any);
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));

/** Sleeps until the room's current deadline has passed, then advances. */
async function advanceWhenDue(p: Player, roomId: string) {
  for (let i = 0; i < 50; i++) {
    const r = await room(roomId);
    const res = await p.call<{ advanced: boolean; retryAfterMs: number | null }>('advanceRound', {
      roomId,
      expectedVersion: r.stateVersion,
    });
    if (res.advanced) return;
    await sleep(Math.min(res.retryAfterMs ?? 100, 1000) + 30);
  }
  throw new Error('room never advanced');
}

async function answerCorrectly(p: Player, roomId: string, round: number) {
  const priv = (await db.doc(`rooms/${roomId}/private/match`).get()).data() as any;
  await p.call('submitAnswer', {
    roomId, round, optionIndex: priv.questions[round].correctIndex,
    clientElapsedMs: 100, clientActionId: `${p.uid}-${round}`,
  });
}

async function answerWrong(p: Player, roomId: string, round: number) {
  const priv = (await db.doc(`rooms/${roomId}/private/match`).get()).data() as any;
  await p.call('submitAnswer', {
    roomId, round, optionIndex: (priv.questions[round].correctIndex + 1) % 4,
    clientElapsedMs: 100, clientActionId: `${p.uid}-${round}`,
  });
}

let host: Player;
let guest: Player;

before(async () => {
  host = await player('Host One');
  guest = await player('Guest Two');
});

after(async () => {
  await Promise.all(apps.map((a) => deleteApp(a)));
});

describe('create and join', () => {
  test('host creates a room; guest joins with the code', async () => {
    const { roomId, code } = await host.call('createRoom', { questionCount: 5, maxPlayers: 2, languageCode: 'en' });
    assert.match(code, /^[A-Z2-9]{6}$/);
    const joined = await guest.call('joinRoom', { code: code.toLowerCase() });
    assert.equal(joined.roomId, roomId);
    const r = await room(roomId);
    assert.equal(r.phase, 'lobby');
    assert.equal(r.memberCount, 2);
    assert.equal(r.hostUid, host.uid);
    const ms = await members(roomId);
    assert.deepEqual(ms.map((m) => m.displayName).sort(), ['Guest Two', 'Host One']);

    // Joining twice is harmless.
    await guest.call('joinRoom', { code });
    assert.equal((await room(roomId)).memberCount, 2);
  });

  test('join errors: unknown code, full room, started match', async () => {
    await rejects(guest.call('joinRoom', { code: 'ZZZZZZ' }), 'room-not-found');
    await rejects(guest.call('joinRoom', { code: 'bad' }), 'room-not-found');

    const { code } = await host.call('createRoom', { questionCount: 5, maxPlayers: 2 });
    await guest.call('joinRoom', { code });
    const third = await player('Third');
    await rejects(third.call('joinRoom', { code }), 'room-full');

    const r2 = await host.call('createRoom', { questionCount: 5, maxPlayers: 3 });
    await guest.call('joinRoom', { code: r2.code });
    await guest.call('setReady', { roomId: r2.roomId, ready: true });
    await host.call('startMatch', { roomId: r2.roomId });
    await rejects(third.call('joinRoom', { code: r2.code }), 'already-started');
  });

  test('invalid settings are rejected', async () => {
    await rejects(host.call('createRoom', { questionCount: 7 }), 'bad-question-count');
    await rejects(host.call('createRoom', { maxPlayers: 99 }), 'bad-max-players');
    await rejects(host.call('createRoom', { category: 'cooking' }), 'bad-category');
  });
});

describe('starting', () => {
  test('only the host can start, and only when everyone is ready', async () => {
    const { roomId, code } = await host.call('createRoom', { questionCount: 5 });
    await rejects(host.call('startMatch', { roomId }), 'too-few-players');
    await guest.call('joinRoom', { code });
    await rejects(host.call('startMatch', { roomId }), 'not-ready');
    await guest.call('setReady', { roomId, ready: true });
    await rejects(guest.call('startMatch', { roomId }), 'not-host');
    await host.call('startMatch', { roomId });
    const r = await room(roomId);
    assert.equal(r.phase, 'countdown');
    assert.equal(r.roundCount, 5);
  });
});

describe('a full match', () => {
  test('answers, reveals, scoring and final standings', async () => {
    const { roomId, code } = await host.call('createRoom', { questionCount: 5, category: 'science' });
    await guest.call('joinRoom', { code });
    await guest.call('setReady', { roomId, ready: true });
    await host.call('startMatch', { roomId });

    await advanceWhenDue(guest, roomId); // countdown -> question 0
    let r = await room(roomId);
    assert.equal(r.phase, 'question');
    assert.equal(r.round, 0);
    assert.equal(r.question.category, 'science');
    assert.equal(r.question.options.length, 4);
    assert.equal('correctIndex' in r.question, false, 'answer key must not be public');
    assert.equal(r.reveal, null);

    for (let round = 0; round < 5; round++) {
      // Host is always right; guest is right only on even rounds.
      await answerCorrectly(host, roomId, round);
      r = await room(roomId);
      assert.equal(r.phase, 'question', 'waits for the guest');
      assert.equal(r.answeredCount, 1);
      if (round % 2 === 0) await answerCorrectly(guest, roomId, round);
      else await answerWrong(guest, roomId, round);

      r = await room(roomId);
      assert.equal(r.phase, 'reveal', 'everyone answered -> immediate reveal');
      assert.equal(r.reveal.results[host.uid].correct, true);
      assert.equal(r.reveal.results[guest.uid].correct, round % 2 === 0);
      assert.equal(r.reveal.correctCount, round % 2 === 0 ? 2 : 1);
      await advanceWhenDue(host, roomId);
    }

    r = await room(roomId);
    assert.equal(r.phase, 'finished');
    assert.equal(r.standings.length, 2);
    assert.equal(r.standings[0].uid, host.uid);
    assert.equal(r.standings[0].correctCount, 5);
    assert.equal(r.standings[1].correctCount, 3);
    assert.ok(r.standings[0].score > r.standings[1].score);
    const ms = await members(roomId);
    assert.equal(ms.find((m) => m.uid === host.uid).score, r.standings[0].score);
  });

  test('timeouts, late and duplicate answers', async () => {
    const { roomId, code } = await host.call('createRoom', { questionCount: 5 });
    await guest.call('joinRoom', { code });
    await guest.call('setReady', { roomId, ready: true });
    await host.call('startMatch', { roomId });
    await advanceWhenDue(host, roomId);

    // Too early to advance: nothing happens.
    const early = await host.call('advanceRound', { roomId, expectedVersion: (await room(roomId)).stateVersion });
    assert.equal(early.advanced, false);
    assert.ok(early.retryAfterMs > 0);

    // A stale version never advances.
    const stale = await host.call('advanceRound', { roomId, expectedVersion: 1 });
    assert.equal(stale.advanced, false);

    await answerCorrectly(host, roomId, 0);
    await answerCorrectly(host, roomId, 0); // retry: idempotent
    assert.equal((await room(roomId)).answeredCount, 1);
    await rejects(
      guest.call('submitAnswer', { roomId, round: 3, optionIndex: 0, clientElapsedMs: 0, clientActionId: 'x' }),
      'late-submission',
    );

    // Guest never answers: the deadline passes and the round is revealed.
    await advanceWhenDue(guest, roomId);
    const r = await room(roomId);
    assert.equal(r.phase, 'reveal');
    assert.deepEqual(r.reveal.results[guest.uid], { optionIndex: null, correct: false, points: 0 });
    assert.equal(r.reveal.results[host.uid].correct, true);

    // Answering after the reveal is too late.
    await rejects(
      guest.call('submitAnswer', { roomId, round: 0, optionIndex: 0, clientElapsedMs: 0, clientActionId: 'y' }),
      'late-submission',
    );
  });
});

describe('leaving and rematch', () => {
  test('host leaving passes host; last player leaving deletes the room', async () => {
    const { roomId, code } = await host.call('createRoom', { questionCount: 5 });
    await guest.call('joinRoom', { code });
    await host.call('leaveRoom', { roomId });
    let r = await room(roomId);
    assert.equal(r.hostUid, guest.uid);
    assert.equal(r.memberCount, 1);
    await guest.call('leaveRoom', { roomId });
    r = await room(roomId);
    assert.equal(r, undefined);
    assert.equal((await db.collection('roomCodes').doc(code).get()).exists, false);
  });

  test('leaving mid-question reveals when nobody else is pending', async () => {
    const { roomId, code } = await host.call('createRoom', { questionCount: 5 });
    await guest.call('joinRoom', { code });
    await guest.call('setReady', { roomId, ready: true });
    await host.call('startMatch', { roomId });
    await advanceWhenDue(host, roomId);
    await answerCorrectly(host, roomId, 0);
    await guest.call('leaveRoom', { roomId });
    const r = await room(roomId);
    assert.equal(r.phase, 'reveal');
    assert.equal(r.memberCount, 1);
  });

  test('rematch brings everyone back to the lobby', async () => {
    const { roomId, code } = await host.call('createRoom', { questionCount: 5 });
    await guest.call('joinRoom', { code });
    await guest.call('setReady', { roomId, ready: true });
    await host.call('startMatch', { roomId });
    await rejects(host.call('rematch', { roomId }), 'wrong-phase');
    await advanceWhenDue(host, roomId);
    for (let round = 0; round < 5; round++) {
      await answerCorrectly(host, roomId, round);
      await answerCorrectly(guest, roomId, round);
      await advanceWhenDue(host, roomId);
    }
    assert.equal((await room(roomId)).phase, 'finished');
    await rejects(guest.call('rematch', { roomId }), 'not-host');
    await host.call('rematch', { roomId });
    const r = await room(roomId);
    assert.equal(r.phase, 'lobby');
    assert.equal(r.standings, null);
    const ms = await members(roomId);
    assert.ok(ms.every((m) => m.score === 0));
    assert.equal(ms.find((m) => m.uid === guest.uid).ready, false);
  });
});
