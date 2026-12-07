// Security-rules tests for progression (M5): rewards, daily reward,
// missions and leaderboards. Run: npm test (starts the emulator).
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, it } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, doc, getDocs, limit, orderBy, query, serverTimestamp,
  setDoc, Timestamp, updateDoc, writeBatch,
} from 'firebase/firestore';

let env;
const as = (uid) => env.authenticatedContext(uid).firestore();
const today = () => Math.floor(Date.now() / 86400000);
const week = () => Math.floor((today() + 3) / 7);
const entry = (over = {}) => ({
  name: 'Lina', avatarKey: 'orbit', totalXp: 0, score: 0, week: week(), weekScore: 0, rewardId: '',
  updatedAt: serverTimestamp(), ...over,
});
const zeroStats = { gamesPlayed: 0, wins: 0, bestScore: 0 };

function profile(over = {}) {
  return {
    displayName: 'Lina', avatarKey: 'orbit', locale: 'ar', totalXp: 0, coins: 0,
    stats: zeroStats, createdAt: new Date(), ...over,
  };
}

async function seed(uid = 'alice', over = {}, extra = async () => {}) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'users', uid), profile(over));
    await extra(db);
  });
}

const missions = (over = {}) => ({
  day: today(), correct: 0, games: 0, streak: 0, roomWins: 0, matchXp: 0, claimed: [], ...over,
});

// A solo match with 10 questions and `correct` right answers, applied on top
// of a fresh profile (or `base` counters).
function soloClaim(db, uid, { rid = 'm_abcdefgh12', correct = 8, score = 900, xp, coins, streak = 4, base = {}, statsBase = zeroStats, entries = true } = {}) {
  const questions = 10;
  const rxp = xp ?? 10 + 5 * correct + (correct === questions ? 20 : 0);
  const rcoins = coins ?? 2 * correct;
  const b = writeBatch(db);
  b.set(doc(db, `users/${uid}/rewards/${rid}`), {
    kind: 'solo', xp: rxp, coins: rcoins, score, correct, questions, bestStreak: streak, won: false,
    createdAt: serverTimestamp(),
  });
  const m0 = { correct: 0, games: 0, streak: 0, roomWins: 0, matchXp: 0, claimed: [], ...base };
  b.update(doc(db, `users/${uid}`), {
    totalXp: (base.totalXp ?? 0) + rxp,
    coins: (base.coins ?? 0) + rcoins,
    stats: { gamesPlayed: statsBase.gamesPlayed + 1, wins: statsBase.wins, bestScore: Math.max(statsBase.bestScore, score) },
    missions: missions({
      correct: m0.correct + correct, games: m0.games + 1, streak: Math.max(m0.streak, streak),
      roomWins: m0.roomWins, matchXp: m0.matchXp + rxp, claimed: m0.claimed,
    }),
    lastRewardId: rid,
    lastMatchAt: serverTimestamp(),
  });
  if (entries) {
    b.set(doc(db, `leaderboard/${uid}`), entry({ totalXp: (base.totalXp ?? 0) + rxp, score, weekScore: score, rewardId: rid }));
  }
  return b.commit();
}

before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-mindrush', firestore: { rules: readFileSync('../firestore.rules', 'utf8') } });
});
after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

describe('match rewards', () => {
  it('a solo match pays XP and coins and adds to both leaderboards', async () => {
    await seed();
    await assertSucceeds(soloClaim(as('alice'), 'alice'));
  });

  it('a perfect match earns the bonus', async () => {
    await seed();
    await assertSucceeds(soloClaim(as('alice'), 'alice', { correct: 10, score: 1400, streak: 10 }));
  });

  it('rejects XP or coins above the caps, and impossible scores', async () => {
    await seed();
    await assertFails(soloClaim(as('alice'), 'alice', { xp: 500 }));
    await assertFails(soloClaim(as('alice'), 'alice', { coins: 100 }));
    await assertFails(soloClaim(as('alice'), 'alice', { score: 1300 }));
    await assertFails(soloClaim(as('alice'), 'alice', { streak: 9 }));
  });

  it('cannot change progress without a reward document', async () => {
    await seed();
    const db = as('alice');
    await assertFails(updateDoc(doc(db, 'users/alice'), { coins: 100, lastRewardId: 'm_abcdefgh12' }));
  });

  it('a reward id is used once', async () => {
    await seed('alice', {}, (db) => setDoc(doc(db, 'users/alice/rewards/m_abcdefgh12'), { kind: 'solo', xp: 1, coins: 0, createdAt: new Date() }));
    await assertFails(soloClaim(as('alice'), 'alice'));
  });

  it('allows one match reward per 20 seconds', async () => {
    await seed('alice', { lastMatchAt: Timestamp.fromMillis(Date.now() - 5000) });
    await assertFails(soloClaim(as('alice'), 'alice'));
    await seed('bob', { lastMatchAt: Timestamp.fromMillis(Date.now() - 60000) });
    await assertSucceeds(soloClaim(as('bob'), 'bob', { entries: false }));
  });

  it('stops match XP at 2000 a day', async () => {
    await seed('alice', { missions: missions({ matchXp: 1990, games: 40 }) });
    const base = { matchXp: 1990, games: 40 };
    await assertFails(soloClaim(as('alice'), 'alice', { base }));
    await assertSucceeds(soloClaim(as('alice'), 'alice', { base, xp: 10, entries: false }));
  });

  it('starts counting again on a new day', async () => {
    await seed('alice', { missions: missions({ day: today() - 1, correct: 30, games: 5, matchXp: 2000 }) });
    // Carrying yesterday's counters over is rejected; fresh counters pass.
    await assertFails(soloClaim(as('alice'), 'alice', { base: { correct: 30, games: 5, matchXp: 2000 }, entries: false }));
    await assertSucceeds(soloClaim(as('alice'), 'alice', { entries: false }));
  });

  it('keeps stats honest', async () => {
    await seed('alice', { stats: { gamesPlayed: 3, wins: 1, bestScore: 1200 } });
    await assertSucceeds(soloClaim(as('alice'), 'alice', { statsBase: { gamesPlayed: 3, wins: 1, bestScore: 1200 }, entries: false }));
    await seed('bob', { stats: { gamesPlayed: 3, wins: 1, bestScore: 1200 } });
    await assertFails(soloClaim(as('bob'), 'bob', { statsBase: { gamesPlayed: 3, wins: 1, bestScore: 100 }, entries: false }));
  });
});

describe('room rewards', () => {
  const settings = { questionCount: 5, category: null, maxPlayers: 2, questionDurationMs: 15000, revealMs: 3000, countdownMs: 3000 };

  async function seedRoom(phase = 'finished') {
    await seed('alice');
    await seed('bob', { displayName: 'Bob Two' });
    await env.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await setDoc(doc(db, 'rooms/r1'), {
        phase, matchNo: 1, settings, memberUids: ['alice', 'bob'],
        standings: [{ uid: 'alice', rank: 1, score: 700 }, { uid: 'bob', rank: 2, score: 300 }],
      });
      await setDoc(doc(db, 'rooms/r1/members/alice'), { uid: 'alice', score: 700, correctCount: 5 });
      await setDoc(doc(db, 'rooms/r1/members/bob'), { uid: 'bob', score: 300, correctCount: 2 });
    });
  }

  function roomClaim(db, uid, { score, correct, won, xp, coins, matchNo = 1 }) {
    const rid = `r_r1_${matchNo}`;
    const perfect = correct === 5;
    const rxp = xp ?? 10 + 5 * correct + (perfect ? 20 : 0) + (won ? 20 : 0);
    const rcoins = coins ?? 2 * correct + (won ? 10 : 0);
    const b = writeBatch(db);
    b.set(doc(db, `users/${uid}/rewards/${rid}`), {
      kind: 'room', xp: rxp, coins: rcoins, score, correct, questions: 5, bestStreak: correct, won,
      roomId: 'r1', matchNo, createdAt: serverTimestamp(),
    });
    b.update(doc(db, `users/${uid}`), {
      totalXp: rxp, coins: rcoins,
      stats: { gamesPlayed: 1, wins: won ? 1 : 0, bestScore: score },
      missions: missions({ correct, games: 1, streak: correct, roomWins: won ? 1 : 0, matchXp: rxp }),
      lastRewardId: rid, lastMatchAt: serverTimestamp(),
    });
    b.set(doc(db, `leaderboard/${uid}`), entry({ name: uid === 'bob' ? 'Bob Two' : 'Lina', totalXp: rxp, score, weekScore: score, rewardId: rid }));
    return b.commit();
  }

  it('the winner and the runner-up claim what the room says', async () => {
    await seedRoom();
    await assertSucceeds(roomClaim(as('alice'), 'alice', { score: 700, correct: 5, won: true }));
    await assertSucceeds(roomClaim(as('bob'), 'bob', { score: 300, correct: 2, won: false }));
  });

  it('rejects a score or a win the room does not show', async () => {
    await seedRoom();
    await assertFails(roomClaim(as('bob'), 'bob', { score: 900, correct: 2, won: false }));
    await assertFails(roomClaim(as('bob'), 'bob', { score: 300, correct: 2, won: true }));
  });

  it('only for a finished match with that number, and only once', async () => {
    await seedRoom('question');
    await assertFails(roomClaim(as('alice'), 'alice', { score: 700, correct: 5, won: true }));
    await seedRoom();
    await assertFails(roomClaim(as('alice'), 'alice', { score: 700, correct: 5, won: true, matchNo: 2 }));
    await assertSucceeds(roomClaim(as('alice'), 'alice', { score: 700, correct: 5, won: true }));
    await env.withSecurityRulesDisabled((ctx) => updateDoc(doc(ctx.firestore(), 'users/alice'), { lastMatchAt: new Date(0) }));
    await assertFails(roomClaim(as('alice'), 'alice', { score: 700, correct: 5, won: true }));
  });
});

describe('daily reward', () => {
  function dailyClaim(db, { uid = 'alice', day = today(), streak = 1, coins = 20, base = 0 } = {}) {
    const rid = `d_${day}`;
    const b = writeBatch(db);
    b.set(doc(db, `users/${uid}/rewards/${rid}`), { kind: 'daily', xp: 0, coins, createdAt: serverTimestamp() });
    b.update(doc(db, `users/${uid}`), { coins: base + coins, daily: { day, streak }, lastRewardId: rid });
    return b.commit();
  }

  it('first claim pays day 1; a second claim the same day fails', async () => {
    await seed();
    await assertSucceeds(dailyClaim(as('alice')));
    await assertFails(dailyClaim(as('alice'), { base: 20 }));
  });

  it('continues the streak from yesterday and resets after a gap', async () => {
    await seed('alice', { daily: { day: today() - 1, streak: 3 } });
    await assertFails(dailyClaim(as('alice'), { streak: 4, coins: 150 }));
    await assertFails(dailyClaim(as('alice'), { streak: 7, coins: 150 }));
    await assertSucceeds(dailyClaim(as('alice'), { streak: 4, coins: 50 }));
    await seed('bob', { daily: { day: today() - 3, streak: 5 } });
    await assertFails(dailyClaim(as('bob'), { uid: 'bob', streak: 6, coins: 80 }));
    await assertSucceeds(dailyClaim(as('bob'), { uid: 'bob', streak: 1, coins: 20 }));
  });

  it('day 7 wraps to day 1', async () => {
    await seed('alice', { daily: { day: today() - 1, streak: 7 } });
    await assertSucceeds(dailyClaim(as('alice'), { streak: 1, coins: 20 }));
  });

  it('cannot claim days far ahead', async () => {
    await seed();
    await assertFails(dailyClaim(as('alice'), { day: today() + 5 }));
  });
});

describe('missions', () => {
  function missionClaim(db, id, xp, coins, m0) {
    const rid = `q_${m0.day}_${id}`;
    const b = writeBatch(db);
    b.set(doc(db, `users/alice/rewards/${rid}`), { kind: 'mission', missionId: id, xp, coins, createdAt: serverTimestamp() });
    b.update(doc(db, 'users/alice'), { totalXp: xp, coins, missions: { ...m0, claimed: [...m0.claimed, id] }, lastRewardId: rid });
    return b.commit();
  }

  it('a completed mission pays once', async () => {
    const m0 = missions({ correct: 15, games: 2 });
    await seed('alice', { missions: m0 });
    await assertSucceeds(missionClaim(as('alice'), 'correct15', 50, 30, m0));
    await seed('alice', { missions: { ...m0, claimed: ['correct15'] } });
    await assertFails(missionClaim(as('alice'), 'correct15', 50, 30, { ...m0, claimed: ['correct15'] }));
  });

  it('an unfinished mission or wrong amounts are rejected', async () => {
    const m0 = missions({ correct: 15, games: 2 });
    await seed('alice', { missions: m0 });
    await assertFails(missionClaim(as('alice'), 'play3', 40, 20, m0));
    await assertFails(missionClaim(as('alice'), 'correct15', 500, 30, m0));
    await assertFails(missionClaim(as('alice'), 'bogus', 10, 10, m0));
  });

  it('an old day\'s missions cannot be claimed', async () => {
    const m0 = missions({ day: today() - 3, correct: 15 });
    await seed('alice', { missions: m0 });
    await assertFails(missionClaim(as('alice'), 'correct15', 50, 30, m0));
  });
});

describe('leaderboard and reward history', () => {
  it('anyone signed in reads the board; nobody writes another player', async () => {
    await seed();
    await assertSucceeds(soloClaim(as('alice'), 'alice'));
    await assertSucceeds(getDocs(query(collection(as('bob'), 'leaderboard'), orderBy('score', 'desc'), limit(20))));
    await assertFails(getDocs(collection(env.unauthenticatedContext().firestore(), 'leaderboard')));
    await assertFails(setDoc(doc(as('bob'), 'leaderboard/alice'), entry()));
  });

  it('scores cannot be inflated or moved to another week', async () => {
    await seed();
    const db = as('alice');
    await assertFails(setDoc(doc(db, 'leaderboard/alice'), entry({ score: 99999 })));
    await assertFails(soloClaim(db, 'alice', { entries: false }).then(() =>
      setDoc(doc(db, 'leaderboard/alice'), entry({ totalXp: 50, score: 900, weekScore: 900, rewardId: 'm_abcdefgh12' }))));
  });

  it('a new week starts the weekly score from zero', async () => {
    await seed('alice', { totalXp: 100 }, (db) => setDoc(doc(db, 'leaderboard/alice'), {
      name: 'Lina', avatarKey: 'orbit', totalXp: 100, score: 5000, week: week() - 2, weekScore: 4000, rewardId: 'm_old0000000', updatedAt: new Date(),
    }));
    const db = as('alice');
    const rid = 'm_abcdefgh12';
    const claim = (weekScore) => {
      const b = writeBatch(db);
      b.set(doc(db, `users/alice/rewards/${rid}`), { kind: 'solo', xp: 50, coins: 16, score: 900, correct: 8, questions: 10, bestStreak: 4, won: false, createdAt: serverTimestamp() });
      b.update(doc(db, 'users/alice'), { totalXp: 150, coins: 16, stats: { gamesPlayed: 1, wins: 0, bestScore: 900 }, missions: missions({ correct: 8, games: 1, streak: 4, matchXp: 50 }), lastRewardId: rid, lastMatchAt: serverTimestamp() });
      b.set(doc(db, 'leaderboard/alice'), entry({ totalXp: 150, score: 5900, weekScore, rewardId: rid }));
      return b.commit();
    };
    await assertFails(claim(4900));
    await assertSucceeds(claim(900));
  });

  it('a name change refreshes the entry without touching the score', async () => {
    await seed();
    const db = as('alice');
    await assertSucceeds(soloClaim(db, 'alice'));
    await assertSucceeds(updateDoc(doc(db, 'leaderboard/alice'), { name: 'Lina New', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(db, 'leaderboard/alice'), { score: 5000, updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(db, 'leaderboard/alice'), { weekScore: 5000, updatedAt: serverTimestamp() }));
  });

  it('reward documents are permanent while the account exists', async () => {
    await seed();
    const db = as('alice');
    await assertSucceeds(soloClaim(db, 'alice', { entries: false }));
    await assertFails(updateDoc(doc(db, 'users/alice/rewards/m_abcdefgh12'), { xp: 999 }));
    await assertFails(deleteDoc(doc(db, 'users/alice/rewards/m_abcdefgh12')));
    const b = writeBatch(db);
    b.delete(doc(db, 'users/alice'));
    b.delete(doc(db, 'users/alice/rewards/m_abcdefgh12'));
    await assertSucceeds(b.commit());
  });
});
