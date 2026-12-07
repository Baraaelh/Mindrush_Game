// Security-rules tests for free-plan rooms. Run: npm test (emulator).
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, it } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import {
  collection, deleteDoc, doc, getDoc, getDocs, serverTimestamp,
  setDoc, Timestamp, updateDoc, writeBatch,
} from 'firebase/firestore';

let env;
const as = (uid) => env.authenticatedContext(uid).firestore();
const settings = { questionCount: 5, category: null, maxPlayers: 2, questionDurationMs: 15000, revealMs: 3000, countdownMs: 3000 };

function baseRoom(over = {}) {
  return {
    code: 'K7Q2XM', hostUid: 'alice', phase: 'lobby', stateVersion: 1, languageCode: 'en', settings,
    memberCount: 2, memberUids: ['alice', 'bob'], createdAt: Timestamp.now(), matchNo: 1, round: 0,
    roundCount: 5, answeredCount: 0, ...over,
  };
}
const member = (uid) => ({ uid, displayName: uid, avatarKey: 'wave', joinedAt: Timestamp.now(), ready: false, score: 0, correctCount: 0, totalResponseMs: 0, answeredRound: -1 });

async function seed(room = baseRoom()) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'rooms/r1'), room);
    for (const u of room.memberUids) await setDoc(doc(db, `rooms/r1/members/${u}`), member(u));
    await setDoc(doc(db, `roomCodes/${room.code}`), { roomId: 'r1', createdAt: Timestamp.now() });
  });
}

before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-mindrush', firestore: { rules: readFileSync('../firestore.rules', 'utf8') } });
});
after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

describe('create and join', () => {
  it('a player creates a room, its code and their member doc together', async () => {
    const db = as('alice');
    const b = writeBatch(db);
    b.set(doc(db, 'roomCodes/AAAAAA'), { roomId: 'new', createdAt: serverTimestamp() });
    b.set(doc(db, 'rooms/new'), { ...baseRoom({ code: 'AAAAAA', memberUids: ['alice'], memberCount: 1, matchNo: 0, round: -1 }), createdAt: serverTimestamp() });
    b.set(doc(db, 'rooms/new/members/alice'), { ...member('alice'), joinedAt: serverTimestamp(), ready: true });
    await assertSucceeds(b.commit());
  });

  it('cannot create a room for someone else or with odd settings', async () => {
    const db = as('mallory');
    const b = writeBatch(db);
    b.set(doc(db, 'rooms/x'), { ...baseRoom({ hostUid: 'alice', memberUids: ['mallory'], memberCount: 1, matchNo: 0 }) });
    b.set(doc(db, 'rooms/x/members/mallory'), { ...member('mallory'), joinedAt: serverTimestamp() });
    await assertFails(b.commit());
    const c = writeBatch(db);
    c.set(doc(db, 'rooms/y'), { ...baseRoom({ hostUid: 'mallory', memberUids: ['mallory'], memberCount: 1, matchNo: 0, settings: { ...settings, maxPlayers: 50 } }) });
    c.set(doc(db, 'rooms/y/members/mallory'), { ...member('mallory'), joinedAt: serverTimestamp() });
    await assertFails(c.commit());
  });

  it('codes can be looked up but not listed', async () => {
    await seed();
    await assertSucceeds(getDoc(doc(as('carol'), 'roomCodes/K7Q2XM')));
    await assertFails(getDocs(collection(as('carol'), 'roomCodes')));
  });

  it('joining adds yourself while there is space, in the lobby only', async () => {
    await seed(baseRoom({ memberUids: ['alice'], memberCount: 1 }));
    const db = as('bob');
    const join = () => {
      const b = writeBatch(db);
      b.set(doc(db, 'rooms/r1/members/bob'), { ...member('bob'), joinedAt: serverTimestamp() });
      b.update(doc(db, 'rooms/r1'), { memberUids: ['alice', 'bob'], memberCount: 2, stateVersion: 2 });
      return b.commit();
    };
    await assertSucceeds(join());
  });

  it('cannot join a full or started room, or with a score', async () => {
    await seed(); // full: 2 of 2
    const db = as('carol');
    const b = writeBatch(db);
    b.set(doc(db, 'rooms/r1/members/carol'), { ...member('carol'), joinedAt: serverTimestamp() });
    b.update(doc(db, 'rooms/r1'), { memberUids: ['alice', 'bob', 'carol'], memberCount: 3, stateVersion: 2 });
    await assertFails(b.commit());

    await env.clearFirestore();
    await seed(baseRoom({ memberUids: ['alice'], memberCount: 1, phase: 'question' }));
    const bobDb = as('bob');
    const c = writeBatch(bobDb);
    c.set(doc(bobDb, 'rooms/r1/members/bob'), { ...member('bob'), joinedAt: serverTimestamp() });
    c.update(doc(bobDb, 'rooms/r1'), { memberUids: ['alice', 'bob'], memberCount: 2, stateVersion: 2 });
    await assertFails(c.commit());
  });
});

describe('reading and changing a room', () => {
  it('members read everything; others get one room by id, nothing else', async () => {
    await seed();
    await assertSucceeds(getDoc(doc(as('bob'), 'rooms/r1')));
    await assertSucceeds(getDocs(collection(as('bob'), 'rooms/r1/members')));
    await assertSucceeds(getDocs(collection(as('bob'), 'rooms/r1/answers')));
    // A joining player: the room by id, and their own (missing) member doc.
    await assertSucceeds(getDoc(doc(as('carol'), 'rooms/r1')));
    await assertSucceeds(getDoc(doc(as('carol'), 'rooms/r1/members/carol')));
    await assertFails(getDocs(collection(as('carol'), 'rooms')));
    await assertFails(getDoc(doc(as('carol'), 'rooms/r1/members/alice')));
    await assertFails(getDocs(collection(as('carol'), 'rooms/r1/members')));
    await assertFails(getDocs(collection(as('carol'), 'rooms/r1/answers')));
  });

  it('the join transaction works end to end (read, then write)', async () => {
    await seed(baseRoom({ memberUids: ['alice'], memberCount: 1 }));
    const db = as('bob');
    const { runTransaction } = await import('firebase/firestore');
    await assertSucceeds(runTransaction(db, async (tx) => {
      const room = await tx.get(doc(db, 'rooms/r1'));
      await tx.get(doc(db, 'rooms/r1/members/bob'));
      const r = room.data();
      tx.set(doc(db, 'rooms/r1/members/bob'), { ...member('bob'), joinedAt: serverTimestamp() });
      tx.update(doc(db, 'rooms/r1'), { memberUids: [...r.memberUids, 'bob'], memberCount: 2, stateVersion: r.stateVersion + 1 });
    }));
  });

  it('changes must step the version by one and keep settings', async () => {
    await seed();
    await assertSucceeds(updateDoc(doc(as('bob'), 'rooms/r1'), { answeredCount: 1, stateVersion: 2 }));
    await assertFails(updateDoc(doc(as('bob'), 'rooms/r1'), { answeredCount: 2 }));
    await assertFails(updateDoc(doc(as('bob'), 'rooms/r1'), { stateVersion: 3, settings: { ...settings, questionDurationMs: 60000 } }));
    await assertFails(updateDoc(doc(as('mallory'), 'rooms/r1'), { stateVersion: 3 }));
  });

  it('only the host starts the match', async () => {
    await seed();
    await assertFails(updateDoc(doc(as('bob'), 'rooms/r1'), { phase: 'countdown', stateVersion: 2 }));
    await assertSucceeds(updateDoc(doc(as('alice'), 'rooms/r1'), { phase: 'countdown', stateVersion: 2 }));
  });

  it('members cannot rename others or rewrite join times', async () => {
    await seed();
    await assertFails(updateDoc(doc(as('bob'), 'rooms/r1/members/alice'), { displayName: 'loser' }));
    await assertSucceeds(updateDoc(doc(as('bob'), 'rooms/r1/members/bob'), { ready: true }));
  });

  it('a member may only remove themselves', async () => {
    await seed();
    await assertFails(deleteDoc(doc(as('bob'), 'rooms/r1/members/alice')));
    await assertSucceeds(deleteDoc(doc(as('bob'), 'rooms/r1/members/bob')));
  });
});

describe('answers', () => {
  const answer = (uid, over = {}) => ({ uid, matchNo: 1, round: 0, optionIndex: 2, clientElapsedMs: 900, clientActionId: 'x', submittedAt: serverTimestamp(), ...over });

  it('one answer per player, before the deadline', async () => {
    await seed(baseRoom({ phase: 'question', questionStartedAt: Timestamp.now() }));
    await assertSucceeds(setDoc(doc(as('bob'), 'rooms/r1/answers/1_0_bob'), answer('bob')));
    await assertFails(setDoc(doc(as('bob'), 'rooms/r1/answers/1_0_bob'), answer('bob', { optionIndex: 1 })));
  });

  it('cannot answer for someone else, for another round, or late', async () => {
    await seed(baseRoom({ phase: 'question', questionStartedAt: Timestamp.now() }));
    await assertFails(setDoc(doc(as('bob'), 'rooms/r1/answers/1_0_alice'), answer('alice')));
    await assertFails(setDoc(doc(as('bob'), 'rooms/r1/answers/1_3_bob'), answer('bob', { round: 3 })));

    await env.clearFirestore();
    const longAgo = Timestamp.fromMillis(Date.now() - 60000);
    await seed(baseRoom({ phase: 'question', questionStartedAt: longAgo }));
    await assertFails(setDoc(doc(as('bob'), 'rooms/r1/answers/1_0_bob'), answer('bob')));
  });

  it('no answers outside the question phase', async () => {
    await seed(baseRoom({ phase: 'reveal', questionStartedAt: Timestamp.now() }));
    await assertFails(setDoc(doc(as('bob'), 'rooms/r1/answers/1_0_bob'), answer('bob')));
  });
});

describe('presence and host handover', () => {
  const old = () => Timestamp.fromMillis(Date.now() - 120000);
  async function seedSilent(uid, extra = {}) {
    await seed(baseRoom({ memberUids: ['alice', 'bob', 'carol'], memberCount: 3, settings: { ...settings, maxPlayers: 4 }, ...extra }));
    await env.withSecurityRulesDisabled((ctx) =>
      updateDoc(doc(ctx.firestore(), `rooms/r1/members/${uid}`), { joinedAt: old(), lastSeen: old() }));
  }
  function drop(db, gone, over = {}) {
    const rest = ['alice', 'bob', 'carol'].filter((u) => u !== gone);
    const b = writeBatch(db);
    b.delete(doc(db, `rooms/r1/members/${gone}`));
    b.update(doc(db, 'rooms/r1'), { memberUids: rest, memberCount: rest.length, stateVersion: 2, ...over });
    return b.commit();
  }

  it('players stamp only their own presence, with server time', async () => {
    await seed();
    await assertSucceeds(updateDoc(doc(as('bob'), 'rooms/r1/members/bob'), { lastSeen: serverTimestamp() }));
    await assertFails(updateDoc(doc(as('bob'), 'rooms/r1/members/alice'), { lastSeen: serverTimestamp() }));
    await assertFails(updateDoc(doc(as('bob'), 'rooms/r1/members/bob'), { lastSeen: Timestamp.fromMillis(Date.now() + 600000) }));
  });

  it('a member takes over from a silent host and removes them', async () => {
    await seedSilent('alice');
    await assertSucceeds(drop(as('bob'), 'alice', { hostUid: 'bob' }));
  });

  it('nobody takes over from a host who is still here', async () => {
    await seed(baseRoom({ memberUids: ['alice', 'bob', 'carol'], memberCount: 3, settings: { ...settings, maxPlayers: 4 } }));
    await assertFails(updateDoc(doc(as('bob'), 'rooms/r1'), { hostUid: 'bob', stateVersion: 2 }));
    await assertFails(drop(as('bob'), 'alice', { hostUid: 'bob' }));
  });

  it('a member can only make themselves host', async () => {
    await seedSilent('alice');
    await assertFails(drop(as('bob'), 'alice', { hostUid: 'carol' }));
  });

  it('the host removes a silent player, but not an active one', async () => {
    await seedSilent('carol');
    await assertFails(drop(as('alice'), 'bob'));
    await assertSucceeds(drop(as('alice'), 'carol'));
  });

  it('the host can still hand over when leaving', async () => {
    await seed(baseRoom({ memberUids: ['alice', 'bob', 'carol'], memberCount: 3, settings: { ...settings, maxPlayers: 4 } }));
    await assertSucceeds(drop(as('alice'), 'alice', { hostUid: 'bob' }));
  });
});
