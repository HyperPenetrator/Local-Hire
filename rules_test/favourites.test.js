const { initializeTestEnvironment, assertFails, assertSucceeds } = require('@firebase/rules-unit-testing');

const PROJECT_ID = 'dhulia-test';
const RULES_PATH = '../firebase/firestore.rules';

describe('Favourites subcollection rules', () => {
  let testEnv;
  let ownerId = 'owner123';
  let otherUserId = 'other456';
  let artistId = 'artist789';

  beforeAll(async () => {
    testEnv = await initializeTestEnvironment({
      projectId: PROJECT_ID,
      firestore: { rules: require('fs').readFileSync(RULES_PATH, 'utf8') },
    });
  });

  afterAll(async () => {
    await testEnv.cleanup();
  });

  beforeEach(async () => {
    await testEnv.clearFirestore();
    ownerId = 'owner123';
    otherUserId = 'other456';
    artistId = 'artist789';
  });

  // Capturing the Firestore instance once per context avoids re-initialising it.
  describe('C13: Owner can read/write own favourites', () => {
    test('owner can create favourite', async () => {
      const db = testEnv.authenticatedContext(ownerId).firestore();
      await assertSucceeds(
        db.doc(`users/${ownerId}/favourites/${artistId}`).set({ addedAt: new Date() })
      );
    });

    test('owner can read own favourite', async () => {
      const db = testEnv.authenticatedContext(ownerId).firestore();
      await db.doc(`users/${ownerId}/favourites/${artistId}`).set({ addedAt: new Date() });

      await assertSucceeds(
        db.doc(`users/${ownerId}/favourites/${artistId}`).get()
      );
    });

    test('owner can delete own favourite', async () => {
      const db = testEnv.authenticatedContext(ownerId).firestore();
      await db.doc(`users/${ownerId}/favourites/${artistId}`).set({ addedAt: new Date() });

      await assertSucceeds(
        db.doc(`users/${ownerId}/favourites/${artistId}`).delete()
      );
    });

    test('owner can query own favourites collection', async () => {
      const db = testEnv.authenticatedContext(ownerId).firestore();
      await db.doc(`users/${ownerId}/favourites/${artistId}`).set({ addedAt: new Date() });

      await assertSucceeds(
        db.collection(`users/${ownerId}/favourites`).get()
      );
    });
  });

  describe('C14: Other users cannot read/write favourites', () => {
    test('other user cannot read someone else favourite', async () => {
      const ownerDb = testEnv.authenticatedContext(ownerId).firestore();
      await ownerDb.doc(`users/${ownerId}/favourites/${artistId}`).set({ addedAt: new Date() });

      await assertFails(
        testEnv.authenticatedContext(otherUserId).firestore()
          .doc(`users/${ownerId}/favourites/${artistId}`)
          .get()
      );
    });

    test('other user cannot create favourite in someone else collection', async () => {
      await assertFails(
        testEnv.authenticatedContext(otherUserId).firestore()
          .doc(`users/${ownerId}/favourites/${artistId}`)
          .set({ addedAt: new Date() })
      );
    });

    test('other user cannot delete someone else favourite', async () => {
      const ownerDb = testEnv.authenticatedContext(ownerId).firestore();
      await ownerDb.doc(`users/${ownerId}/favourites/${artistId}`).set({ addedAt: new Date() });

      await assertFails(
        testEnv.authenticatedContext(otherUserId).firestore()
          .doc(`users/${ownerId}/favourites/${artistId}`)
          .delete()
      );
    });

    test('unauthenticated cannot read favourites', async () => {
      await assertFails(
        testEnv.unauthenticatedContext().firestore()
          .doc(`users/${ownerId}/favourites/${artistId}`)
          .get()
      );
    });

    test('unauthenticated cannot create favourites', async () => {
      await assertFails(
        testEnv.unauthenticatedContext().firestore()
          .doc(`users/${ownerId}/favourites/${artistId}`)
          .set({ addedAt: new Date() })
      );
    });

    test('owner cannot write into another user favourites collection', async () => {
      const ownerDb = testEnv.authenticatedContext(ownerId).firestore();
      await assertFails(
        ownerDb.doc(`users/${otherUserId}/favourites/${artistId}`).set({ addedAt: new Date() })
      );
    });
  });
});
