// Security-rules tests for the cosmetics shop: purchases and equipping.
// Run: npm test (starts the emulator).
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, it } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { doc, serverTimestamp, setDoc, updateDoc } from 'firebase/firestore';

let env;
const as = (uid) => env.authenticatedContext(uid).firestore();
const me = () => doc(as('alice'), 'users', 'alice');

async function seed(over = {}, entry) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'users', 'alice'), {
      displayName: 'Lina', avatarKey: 'orbit', totalXp: 0, coins: 1000,
      stats: { gamesPlayed: 0, wins: 0, bestScore: 0 }, createdAt: new Date(), ...over,
    });
    if (entry) await setDoc(doc(db, 'leaderboard', 'alice'), entry);
  });
}

before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-mindrush', firestore: { rules: readFileSync('../firestore.rules', 'utf8') } });
});
after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

describe('purchases', () => {
  it('buying takes the exact price and appends the item', async () => {
    await seed();
    await assertSucceeds(updateDoc(me(), { coins: 700, unlocked: ['avatar:nova'] }));
  });

  it('a second item is appended after the first', async () => {
    await seed({ coins: 500, unlocked: ['avatar:nova'] });
    await assertSucceeds(updateDoc(me(), { coins: 300, unlocked: ['avatar:nova', 'frame:violet'] }));
  });

  it('rejects a wrong price', async () => {
    await seed();
    await assertFails(updateDoc(me(), { coins: 900, unlocked: ['avatar:nova'] }));
    await assertFails(updateDoc(me(), { coins: 1000, unlocked: ['frame:gold'] }));
  });

  it('rejects buying without enough coins', async () => {
    await seed({ coins: 100 });
    await assertFails(updateDoc(me(), { coins: -200, unlocked: ['avatar:nova'] }));
  });

  it('rejects unknown items, repeats and several items at once', async () => {
    await seed({ coins: 1000, unlocked: ['avatar:nova'] });
    await assertFails(updateDoc(me(), { coins: 1000, unlocked: ['avatar:nova', 'frame:rainbow'] }));
    await assertFails(updateDoc(me(), { coins: 700, unlocked: ['avatar:nova', 'avatar:nova'] }));
    await assertFails(updateDoc(me(), { coins: 500, unlocked: ['avatar:nova', 'frame:violet', 'frame:cyan'] }));
    await assertFails(updateDoc(me(), { coins: 700, unlocked: ['avatar:pulse'] }));
  });

  it('a purchase cannot change anything else', async () => {
    await seed();
    await assertFails(updateDoc(me(), { coins: 700, unlocked: ['avatar:nova'], totalXp: 5000 }));
    await assertFails(updateDoc(me(), { coins: 700, unlocked: ['avatar:nova'], avatarKey: 'nova' }));
  });

  it('another player cannot buy for you', async () => {
    await seed();
    await assertFails(updateDoc(doc(as('bob'), 'users', 'alice'), { coins: 700, unlocked: ['avatar:nova'] }));
  });
});

describe('equipping', () => {
  it('equips an owned avatar and frame', async () => {
    await seed({ unlocked: ['avatar:crown', 'frame:gold'] });
    await assertSucceeds(updateDoc(me(), { avatarKey: 'crown', frameKey: 'gold' }));
    await assertSucceeds(updateDoc(me(), { avatarKey: 'wave', frameKey: 'none' }));
  });

  it('rejects avatars and frames that are not owned', async () => {
    await seed({ unlocked: ['frame:gold'] });
    await assertFails(updateDoc(me(), { avatarKey: 'crown' }));
    await assertFails(updateDoc(me(), { frameKey: 'spectrum' }));
    await assertFails(updateDoc(me(), { frameKey: 'unknown' }));
  });

  it('a new profile can only start with a free avatar', async () => {
    const start = (avatarKey) => setDoc(doc(as('bob'), 'users', 'bob'), {
      displayName: 'Bob', avatarKey, totalXp: 0, coins: 0,
      stats: { gamesPlayed: 0, wins: 0, bestScore: 0 }, createdAt: serverTimestamp(),
    });
    await assertFails(start('crown'));
    await assertSucceeds(start('hex'));
  });

  it('the leaderboard entry shows the equipped avatar and frame', async () => {
    const entry = {
      name: 'Lina', avatarKey: 'orbit', totalXp: 0, score: 100, week: 1, weekScore: 100,
      rewardId: 'm_x', updatedAt: new Date(),
    };
    await seed({ avatarKey: 'crown', frameKey: 'gold', unlocked: ['avatar:crown', 'frame:gold'] }, entry);
    const lb = doc(as('alice'), 'leaderboard', 'alice');
    await assertSucceeds(updateDoc(lb, { avatarKey: 'crown', frameKey: 'gold', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(lb, { avatarKey: 'nova', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(lb, { frameKey: 'spectrum', updatedAt: serverTimestamp() }));
  });
});
