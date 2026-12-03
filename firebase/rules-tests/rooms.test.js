// Security-rules tests for rooms. Run: npm test (starts the emulator).
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, it } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { collection, doc, getDoc, getDocs, setDoc, updateDoc } from 'firebase/firestore';

let env;
const as = (uid) => env.authenticatedContext(uid).firestore();

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-mindrush',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});
after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'rooms/r1'), { code: 'K7Q2XM', hostUid: 'alice', phase: 'question' });
    await setDoc(doc(db, 'rooms/r1/members/alice'), { uid: 'alice', score: 0 });
    await setDoc(doc(db, 'rooms/r1/members/bob'), { uid: 'bob', score: 0 });
    await setDoc(doc(db, 'rooms/r1/private/match'), { questions: [{ correctIndex: 2 }] });
    await setDoc(doc(db, 'rooms/r1/answers/0_bob'), { optionIndex: 2 });
    await setDoc(doc(db, 'roomCodes/K7Q2XM'), { roomId: 'r1' });
  });
});

describe('rooms', () => {
  it('members can read the room and the member list', async () => {
    await assertSucceeds(getDoc(doc(as('alice'), 'rooms/r1')));
    await assertSucceeds(getDocs(collection(as('bob'), 'rooms/r1/members')));
  });

  it('outsiders and signed-out users cannot read', async () => {
    await assertFails(getDoc(doc(as('mallory'), 'rooms/r1')));
    await assertFails(getDocs(collection(as('mallory'), 'rooms/r1/members')));
    await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'rooms/r1')));
  });

  it('nobody can read answer keys, submitted answers or code lookups', async () => {
    await assertFails(getDoc(doc(as('alice'), 'rooms/r1/private/match')));
    await assertFails(getDocs(collection(as('alice'), 'rooms/r1/answers')));
    await assertFails(getDoc(doc(as('alice'), 'roomCodes/K7Q2XM')));
  });

  it('clients cannot write rooms, members, or scores', async () => {
    await assertFails(updateDoc(doc(as('alice'), 'rooms/r1'), { phase: 'finished' }));
    await assertFails(updateDoc(doc(as('alice'), 'rooms/r1/members/alice'), { score: 9999 }));
    await assertFails(setDoc(doc(as('mallory'), 'rooms/r1/members/mallory'), { uid: 'mallory' }));
    await assertFails(setDoc(doc(as('alice'), 'rooms/r2'), { hostUid: 'alice' }));
    await assertFails(setDoc(doc(as('bob'), 'rooms/r1/answers/0_bob'), { optionIndex: 1 }));
  });
});
