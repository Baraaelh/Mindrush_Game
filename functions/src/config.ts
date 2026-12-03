/**
 * Server configuration. Timings follow BRD section 7; they move to Remote
 * Config later.
 */

/**
 * Region for all functions. Keep it close to the Firestore database location
 * (Firestore → Settings in the console) to keep answer latency low.
 */
export const REGION = 'europe-west1';

/**
 * Emulator tests set MINDRUSH_FAST_TIMERS=1 to shrink every timer so a full
 * match runs in seconds. Never set in production.
 */
const FAST = process.env.MINDRUSH_FAST_TIMERS === '1';

export const QUESTION_DURATION_MS = FAST ? 2_000 : 15_000;
export const REVEAL_MS = FAST ? 300 : 3_000;
export const COUNTDOWN_MS = FAST ? 300 : 3_000;

/** Answers received up to this long after the deadline still count. */
export const ACCEPT_GRACE_MS = FAST ? 200 : 800;

/**
 * A client may claim to have answered faster than the server saw, by at most
 * this much (network latency). Larger claims are clamped.
 */
export const MAX_LATENCY_CREDIT_MS = 1_500;

export const MIN_PLAYERS = 2;
export const MAX_PLAYERS_LIMIT = 8;
export const QUESTION_COUNTS = [5, 10, 15, 20] as const;
export const LANGUAGES = ['en', 'ar'] as const;
export const CATEGORIES = [
  'general',
  'science',
  'history',
  'geography',
  'sports',
  'technology',
] as const;

/** Rooms are deleted this long after creation. */
export const ROOM_TTL_MS = 2 * 60 * 60 * 1000;
