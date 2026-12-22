// Teste firestore.rules sur l'émulateur local : npm test
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  orderBy,
  query,
  setDoc,
  updateDoc,
  where,
} from 'firebase/firestore';

const read = (path) => readFileSync(new URL(path, import.meta.url), 'utf8');

// Documents produits par les modèles Dart (voir test/data/models_test.dart) :
// si un modèle et les règles divergent, l'un des deux tests échoue.
const isDate = /^\d{4}-\d\d-\d\dT.*Z$/;
const samples = JSON.parse(read('samples.json'), (_, value) =>
  typeof value === 'string' && isDate.test(value) ? new Date(value) : value,
);

const owned = {
  workouts: 'startedAt',
  goals: 'createdAt',
  nutrition_entries: 'consumedAt',
  notifications: 'createdAt',
  device_tokens: 'updatedAt',
};

// Pour chaque collection, des modifications qui doivent être refusées.
const invalid = {
  workouts: [
    { status: 'fini' },
    { durationSeconds: -1 },
    { completedAt: null },
    { completedAt: new Date('2020-01-01') },
    { title: '' },
  ],
  goals: [{ targetValue: 0 }, { type: 'argent' }, { deadline: 'demain' }],
  nutrition_entries: [{ calories: 0 }, { quantity: 0 }, { foodName: '' }],
  notifications: [{ targetRoute: 'https://exemple.com' }, { type: 'pub' }],
  device_tokens: [{ platform: 'web' }, { token: '' }],
};

let env;
let alice;
let bob;
let guest;

const seed = (path, data) =>
  env.withSecurityRulesDisabled((context) =>
    setDoc(doc(context.firestore(), path), data),
  );

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-fitlife',
    firestore: { rules: read('../firestore.rules') },
  });
  const as = (uid, claims = {}) =>
    env
      .authenticatedContext(uid, { email: `${uid}@example.com`, ...claims })
      .firestore();
  alice = as('alice');
  bob = as('bob');
  guest = env.unauthenticatedContext().firestore();
  env.admin = as('root', { admin: true });
});
beforeEach(() => env.clearFirestore());
after(() => env.cleanup());

for (const [name, dateField] of Object.entries(owned)) {
  describe(name, () => {
    const path = `${name}/one`;
    const sample = samples[name];

    test('le propriétaire crée, lit, liste et supprime', async () => {
      await assertSucceeds(getDoc(doc(alice, path)));
      await assertSucceeds(setDoc(doc(alice, path), sample));
      await assertSucceeds(getDoc(doc(alice, path)));
      await assertSucceeds(
        getDocs(
          query(
            collection(alice, name),
            where('userId', '==', 'alice'),
            orderBy(dateField, 'desc'),
          ),
        ),
      );
      await assertSucceeds(deleteDoc(doc(alice, path)));
    });

    test('un autre utilisateur et un visiteur sont refusés', async () => {
      await seed(path, sample);
      for (const other of [bob, guest]) {
        await assertFails(getDoc(doc(other, path)));
        await assertFails(updateDoc(doc(other, path), { userId: 'bob' }));
        await assertFails(deleteDoc(doc(other, path)));
        await assertFails(
          getDocs(
            query(collection(other, name), where('userId', '==', 'alice')),
          ),
        );
      }
      // Lister sans filtrer sur son propre userId est refusé aussi.
      await assertFails(getDocs(collection(alice, name)));
    });

    test("impossible d'écrire au nom d'un autre", async () => {
      await assertFails(setDoc(doc(bob, path), sample));
      await seed(path, sample);
      await assertFails(updateDoc(doc(alice, path), { userId: 'bob' }));
    });

    test('les données invalides sont refusées', async () => {
      for (const change of [...invalid[name], { champInconnu: 1 }]) {
        await assertFails(setDoc(doc(alice, path), { ...sample, ...change }));
      }
      const { [dateField]: _, ...incomplete } = sample;
      await assertFails(setDoc(doc(alice, path), incomplete));
    });
  });
}

test('un objectif peut progresser, sans changer de date de création', async () => {
  await seed('goals/one', samples.goals);
  const goal = doc(alice, 'goals/one');
  await assertSucceeds(updateDoc(goal, { currentValue: 71 }));
  await assertFails(updateDoc(goal, { createdAt: new Date() }));
});

test('une notification peut seulement être marquée comme lue', async () => {
  await seed('notifications/one', samples.notifications);
  const notification = doc(alice, 'notifications/one');
  await assertSucceeds(updateDoc(notification, { isRead: true }));
  await assertFails(updateDoc(notification, { title: 'Autre' }));
});

describe('users', () => {
  test('chacun gère uniquement son profil', async () => {
    await assertSucceeds(setDoc(doc(alice, 'users/alice'), samples.users));
    await assertSucceeds(updateDoc(doc(alice, 'users/alice'), { weightKg: 64 }));
    for (const other of [bob, guest]) {
      await assertFails(getDoc(doc(other, 'users/alice')));
      await assertFails(updateDoc(doc(other, 'users/alice'), { weightKg: 60 }));
    }
    await assertFails(getDocs(collection(alice, 'users')));
  });

  test('profil invalide refusé', async () => {
    for (const change of [
      { email: 'bob@example.com' },
      { heightCm: 5 },
      { weightKg: 'lourd' },
      { preferredLanguage: 'de' },
      { admin: true },
    ]) {
      await assertFails(
        setDoc(doc(alice, 'users/alice'), { ...samples.users, ...change }),
      );
    }
  });
});

describe('exercises', () => {
  const [{ id, ...exercise }] = JSON.parse(read('../assets/seed/exercises.json'));

  test('lecture réservée aux connectés, écriture aux administrateurs', async () => {
    const path = `exercises/${id}`;
    await assertFails(setDoc(doc(alice, path), exercise));
    await assertSucceeds(setDoc(doc(env.admin, path), exercise));
    await assertSucceeds(getDocs(collection(alice, 'exercises')));
    await assertFails(getDoc(doc(guest, path)));
  });
});

test('une collection inconnue est refusée', async () => {
  await assertFails(setDoc(doc(alice, 'autre/one'), { userId: 'alice' }));
});
