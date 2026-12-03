import {
  ACCEPT_GRACE_MS,
  MAX_LATENCY_CREDIT_MS,
} from '../config';
import type { Member, PrivateQuestion, Room, Standing } from './types';

/** BRD 7: 100 for a correct answer plus a 0-50 bonus for time left. */
export function pointsFor(correct: boolean, responseMs: number, limitMs: number): number {
  if (!correct || limitMs <= 0) return 0;
  const left = Math.min(Math.max(limitMs - responseMs, 0), limitMs);
  return 100 + Math.round((50 * left) / limitMs);
}

/**
 * Response time used for scoring. The client's own measurement is fair to
 * players on slow networks, but it is clamped: never below what the server
 * observed minus a latency allowance, never above the question duration.
 */
export function responseTime(
  clientElapsedMs: number,
  serverElapsedMs: number,
  limitMs: number,
): number {
  const floor = Math.max(0, serverElapsedMs - MAX_LATENCY_CREDIT_MS);
  const claimed = Number.isFinite(clientElapsedMs) ? clientElapsedMs : serverElapsedMs;
  return Math.round(Math.min(Math.max(claimed, floor), limitMs));
}

/** Whether a time-based transition is due for [room] at [now]. */
export function isAdvanceDue(room: Room, now: number): boolean {
  switch (room.phase) {
    case 'countdown':
    case 'reveal':
      return room.phaseEndsAt !== null && now >= room.phaseEndsAt;
    case 'question':
      return room.deadline !== null && now >= room.deadline + ACCEPT_GRACE_MS;
    default:
      return false;
  }
}

/** Milliseconds until the next transition is due (0 if due now). */
export function msUntilDue(room: Room, now: number): number | null {
  const at =
    room.phase === 'question'
      ? room.deadline === null ? null : room.deadline + ACCEPT_GRACE_MS
      : room.phase === 'countdown' || room.phase === 'reveal'
        ? room.phaseEndsAt
        : null;
  return at === null ? null : Math.max(0, at - now);
}

export function canAcceptAnswer(room: Room, round: number, now: number): boolean {
  return (
    room.phase === 'question' &&
    room.round === round &&
    room.deadline !== null &&
    now <= room.deadline + ACCEPT_GRACE_MS
  );
}

/** Earliest-joined remaining member becomes host. */
export function nextHost(members: Member[], leavingUid: string): string | null {
  const rest = members
    .filter((m) => m.uid !== leavingUid)
    .sort((a, b) => a.joinedAt - b.joinedAt || a.uid.localeCompare(b.uid));
  return rest[0]?.uid ?? null;
}

/**
 * Final ranking (BRD 7 tie-break): score, then correct answers, then lower
 * total response time, then earlier join. Equal on all keys share a rank.
 */
export function rankMembers(members: Member[]): Standing[] {
  const sorted = [...members].sort(
    (a, b) =>
      b.score - a.score ||
      b.correctCount - a.correctCount ||
      a.totalResponseMs - b.totalResponseMs ||
      a.joinedAt - b.joinedAt,
  );
  const out: Standing[] = [];
  sorted.forEach((m, i) => {
    const prev = sorted[i - 1];
    const tied =
      prev !== undefined &&
      prev.score === m.score &&
      prev.correctCount === m.correctCount &&
      prev.totalResponseMs === m.totalResponseMs;
    out.push({
      uid: m.uid,
      displayName: m.displayName,
      avatarKey: m.avatarKey,
      score: m.score,
      correctCount: m.correctCount,
      rank: tied ? out[i - 1].rank : i + 1,
    });
  });
  return out;
}

const CODE_ALPHABET = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789'; // no 0/O, 1/I/L

export function generateCode(random: () => number = Math.random): string {
  let code = '';
  for (let i = 0; i < 6; i++) {
    code += CODE_ALPHABET[Math.floor(random() * CODE_ALPHABET.length)];
  }
  return code;
}

export function normalizeCode(input: unknown): string | null {
  if (typeof input !== 'string') return null;
  const code = input.trim().toUpperCase();
  return /^[ABCDEFGHJKMNPQRSTUVWXYZ23456789]{6}$/.test(code) ? code : null;
}

/** Strips server-only fields. */
export function toPublic(q: PrivateQuestion) {
  return {
    id: q.id,
    prompt: q.prompt,
    options: q.options,
    category: q.category,
    difficulty: q.difficulty,
  };
}
