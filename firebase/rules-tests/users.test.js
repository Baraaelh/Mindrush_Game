// Security-rules tests for users/{uid}. Run: npm test (starts the emulator).
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, it } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  deleteDoc,
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
  updateDoc,
} from 'firebase/firestore';

let env;

const starting = (overrides = {}) => ({
  displayName: 'Player 1234',
  avatarKey: 'wave',
  locale: 'en',
  level: 1,
  xp: 0,
  coins: 0,
  stats: { gamesPlayed: 0, wins: 0, bestScore: 0 },
  createdAt: serverTimestamp(),
  ...overrides,
});

const as = (uid) => env.authenticatedContext(uid).firestore();

async function seed(uid, data = {}) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'users', uid), {
      displayName: 'Lina',
      avatarKey: 'orbit',
      locale: 'ar',
      level: 3,
      xp: 120,
      coins: 50,
      stats: { gamesPlayed: 4, wins: 1, bestScore: 900 },
      createdAt: new Date(),
      ...data,
    });
  });
}

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-mindrush',
    firestore: { rules: readFileSync('../firestore.rules', 'utf8') },
  });
});

after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

describe('create', () => {
  it('owner can create the starting profile', async () => {
    await assertSucceeds(setDoc(doc(as('alice'), 'users', 'alice'), starting()));
  });

  it('accepts an Arabic name and no locale', async () => {
    const data = starting({ displayName: 'يوسف ناصر' });
    delete data.locale;
    await assertSucceeds(setDoc(doc(as('alice'), 'users', 'alice'), data));
  });

  it('cannot create someone else\'s profile', async () => {
    await assertFails(setDoc(doc(as('mallory'), 'users', 'alice'), starting()));
  });

  it('signed-out users cannot create', async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertFails(setDoc(doc(db, 'users', 'alice'), starting()));
  });

  for (const [field, value] of [
    ['level', 50],
    ['xp', 9999],
    ['coins', 1000000],
    ['stats', { gamesPlayed: 0, wins: 99, bestScore: 0 }],
  ]) {
    it(`cannot start with ${field} = ${JSON.stringify(value)}`, async () => {
      await assertFails(
        setDoc(doc(as('alice'), 'users', 'alice'), starting({ [field]: value })),
      );
    });
  }

  it('rejects extra fields', async () => {
    await assertFails(
      setDoc(doc(as('alice'), 'users', 'alice'), starting({ isAdmin: true })),
    );
  });

  it('rejects a client-chosen createdAt', async () => {
    await assertFails(
      setDoc(doc(as('alice'), 'users', 'alice'), starting({ createdAt: new Date(0) })),
    );
  });

  for (const name of ['Al', 'A'.repeat(17), ' Ali', 'Ali  B', 'bad<name>', 42]) {
    it(`rejects display name ${JSON.stringify(name)}`, async () => {
      await assertFails(
        setDoc(doc(as('alice'), 'users', 'alice'), starting({ displayName: name })),
      );
    });
  }

  it('rejects an unknown avatar and locale', async () => {
    await assertFails(
      setDoc(doc(as('alice'), 'users', 'alice'), starting({ avatarKey: 'gold-frame' })),
    );
    await assertFails(
      setDoc(doc(as('alice'), 'users', 'alice'), starting({ locale: 'fr' })),
    );
  });
});

describe('read', () => {
  it('owner can read, others cannot', async () => {
    await seed('alice');
    await assertSucceeds(getDoc(doc(as('alice'), 'users', 'alice')));
    await assertFails(getDoc(doc(as('bob'), 'users', 'alice')));
    await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'users', 'alice')));
  });
});

describe('update', () => {
  it('owner can change name, avatar and locale', async () => {
    await seed('alice');
    await assertSucceeds(
      updateDoc(doc(as('alice'), 'users', 'alice'), {
        displayName: 'Lina Haddad',
        avatarKey: 'grid',
        locale: 'en',
      }),
    );
  });

  for (const [field, value] of [
    ['level', 99],
    ['xp', 100000],
    ['coins', 999999],
    ['stats.wins', 500],
    ['createdAt', new Date(0)],
  ]) {
    it(`cannot change ${field}`, async () => {
      await seed('alice');
      await assertFails(updateDoc(doc(as('alice'), 'users', 'alice'), { [field]: value }));
    });
  }

  it('cannot sneak progression in with a valid name change', async () => {
    await seed('alice');
    await assertFails(
      updateDoc(doc(as('alice'), 'users', 'alice'), { displayName: 'Ok Name', coins: 10 ** 6 }),
    );
  });

  it('cannot set an invalid name', async () => {
    await seed('alice');
    await assertFails(updateDoc(doc(as('alice'), 'users', 'alice'), { displayName: 'x' }));
  });

  it('cannot edit someone else', async () => {
    await seed('alice');
    await assertFails(updateDoc(doc(as('bob'), 'users', 'alice'), { displayName: 'Hacked' }));
  });
});

describe('delete', () => {
  it('owner can delete, others cannot', async () => {
    await seed('alice');
    await assertFails(deleteDoc(doc(as('bob'), 'users', 'alice')));
    await assertSucceeds(deleteDoc(doc(as('alice'), 'users', 'alice')));
  });
});

describe('everything else is closed', () => {
  it('no reads or writes outside users', async () => {
    await assertFails(getDoc(doc(as('alice'), 'questions', 'q1')));
    await assertFails(setDoc(doc(as('alice'), 'leaderboards', 'weekly'), { top: [] }));
  });
});
