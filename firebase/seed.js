// Envoie les exercices de démonstration dans Firestore, avec le SDK Admin.
// Usage : npm run seed -- <id-du-projet>
import { readFileSync } from 'node:fs';
import { initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';

const projectId = process.argv[2];
const emulator = process.env.FIRESTORE_EMULATOR_HOST;
if (!projectId) {
  console.error('Indiquez le projet : npm run seed -- <id-du-projet>');
  process.exit(1);
}
if (!emulator && !process.env.GOOGLE_APPLICATION_CREDENTIALS) {
  console.error(
    'GOOGLE_APPLICATION_CREDENTIALS doit pointer vers la clé du compte de ' +
      'service, conservée hors du dépôt.',
  );
  process.exit(1);
}

initializeApp({ projectId });
const firestore = getFirestore();
const source = new URL('../assets/seed/exercises.json', import.meta.url);
const exercises = JSON.parse(readFileSync(source, 'utf8'));

const batch = firestore.batch();
for (const { id, ...data } of exercises) {
  batch.set(firestore.collection('exercises').doc(id), data);
}
await batch.commit();
console.log(`${exercises.length} exercices envoyés vers ${projectId}.`);
