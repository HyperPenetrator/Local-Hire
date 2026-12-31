const { initializeTestEnvironment, assertFails, assertSucceeds } = require('@firebase/rules-unit-testing');
const firebase = require('firebase/compat/app');
require('firebase/compat/firestore');

const PROJECT_ID = 'dhulia-test';
const RULES_PATH = '../firebase/firestore.rules';

describe('Photos subcollection rules', () => {
  let testEnv;
  let artistId = 'artist123';
  let otherArtistId = 'artist456';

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
    artistId = 'artist123';
    otherArtistId = 'artist456';
  });

  const createArtistDoc = (uid, data = {}) => ({
    name: 'Test Artist',
    nameLower: 'test artist',
    categories: ['bihu'],
    groupSize: 'solo',
    districts: ['kamrup'],
    priceFrom: 5000,
    priceNote: 'negotiable',
    languages: ['assamese'],
    bio: 'Test bio',
    videoLinks: [],
    phone: '9876543210',
    whatsapp: '9876543210',
    unavailableDates: [],
    verified: false,
    ratingSum: 0,
    ratingCount: 0,
    hidden: false,
    photosCount: 0,
    ...data,
  });

  const createPhotoDoc = (overrides = {}) => ({
    order: 0,
    thumb: firebase.firestore.Blob.fromUint8Array(new Uint8Array(1000)),
    full: firebase.firestore.Blob.fromUint8Array(new Uint8Array(50000)),
    createdAt: { seconds: Date.now() / 1000, nanoseconds: 0 },
    ...overrides,
  });

  describe('Read access', () => {
    test('signed in user can read photos', async () => {
      const user = testEnv.authenticatedContext('user123');
      const artist = testEnv.authenticatedContext(artistId);
      const db = user.firestore();
      const artistDb = artist.firestore();

      await artistDb.doc(`artists/${artistId}`).set(createArtistDoc(artistId, { photosCount: 1 }));
      await artistDb.collection(`artists/${artistId}/photos`).doc('photo1').set(createPhotoDoc());

      await assertSucceeds(db.collection(`artists/${artistId}/photos`).doc('photo1').get());
    });

    test('unauthenticated user can read photos', async () => {
      const db = testEnv.unauthenticatedContext().firestore();
      await assertSucceeds(db.collection(`artists/${artistId}/photos`).doc('photo1').get());
    });
  });

  describe('Write access - create', () => {
    test('owning artist can create photo', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createArtistDoc(artistId, { photosCount: 0 }));

      await assertSucceeds(
        db.collection(`artists/${artistId}/photos`).doc('photo1').set(createPhotoDoc({ order: 0 }))
      );
    });

    test('owner can upload photo when verified/hidden/rating fields are absent', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set({
        name: 'Test Artist',
        nameLower: 'test artist',
        categories: ['bihu'],
        groupSize: 'solo',
        districts: ['kamrup'],
        priceFrom: 5000,
        priceNote: 'negotiable',
        languages: ['assamese'],
        bio: 'Test bio',
        videoLinks: [],
        phone: '9876543210',
        whatsapp: '9876543210',
        unavailableDates: [],
        photosCount: 0,
      });

      await assertSucceeds(
        db.collection(`artists/${artistId}/photos`).doc('photo1').set(createPhotoDoc({ order: 0 }))
      );
    });

    test('other user cannot upload photo when verified/hidden/rating fields are absent', async () => {
      const otherArtist = testEnv.authenticatedContext(otherArtistId);
      const db = otherArtist.firestore();

      await testEnv.withSecurityRulesDisabled(async (context) => {
        await context.firestore().doc(`artists/${artistId}`).set({
          name: 'Test Artist',
          nameLower: 'test artist',
          categories: ['bihu'],
          groupSize: 'solo',
          districts: ['kamrup'],
          priceFrom: 5000,
          priceNote: 'negotiable',
          languages: ['assamese'],
          bio: 'Test bio',
          videoLinks: [],
          phone: '9876543210',
          whatsapp: '9876543210',
          unavailableDates: [],
          photosCount: 0,
        });
      });

      await assertFails(
        db.collection(`artists/${artistId}/photos`).doc('photo1').set(createPhotoDoc({ order: 0 }))
      );
    });

    test('other artist cannot create photo', async () => {
      const otherArtist = testEnv.authenticatedContext(otherArtistId);
      const db = otherArtist.firestore();

      await testEnv.withSecurityRulesDisabled(async (context) => {
        await context.firestore().doc(`artists/${artistId}`).set(createArtistDoc(artistId, { photosCount: 0 }));
      });

      await assertFails(
        db.collection(`artists/${artistId}/photos`).doc('photo1').set(createPhotoDoc({ order: 0 }))
      );
    });

    test('unauthenticated user cannot create photo', async () => {
      const db = testEnv.unauthenticatedContext().firestore();

      await assertFails(
        db.collection(`artists/${artistId}/photos`).doc('photo1').set(createPhotoDoc({ order: 0 }))
      );
    });

    test('cannot create photo if full exceeds 900 KB', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createArtistDoc(artistId, { photosCount: 0 }));

      const largePhoto = createPhotoDoc({
        full: firebase.firestore.Blob.fromUint8Array(new Uint8Array(1000 * 1024)),
      });

      await assertFails(
        db.collection(`artists/${artistId}/photos`).doc('photo1').set(largePhoto)
      );
    });

    test('cannot create 5th photo (max 4 per artist)', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createArtistDoc(artistId, { photosCount: 4 }));

      await assertFails(
        db.collection(`artists/${artistId}/photos`).doc('photo5').set(createPhotoDoc({ order: 4 }))
      );
    });

    test('cannot create photo without required fields', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createArtistDoc(artistId, { photosCount: 0 }));

      await assertFails(
        db.collection(`artists/${artistId}/photos`).doc('photo1').set({ order: 0 })
      );
    });
  });

  describe('Write access - update', () => {
    test('owning artist can update photo', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createArtistDoc(artistId, { photosCount: 1 }));
      await db.collection(`artists/${artistId}/photos`).doc('photo1').set(createPhotoDoc({ order: 0 }));

      await assertSucceeds(
        db.collection(`artists/${artistId}/photos`).doc('photo1').update({ order: 1 })
      );
    });

    test('other artist cannot update photo', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const otherArtist = testEnv.authenticatedContext(otherArtistId);
      const artistDb = artist.firestore();
      const db = otherArtist.firestore();

      await artistDb.doc(`artists/${artistId}`).set(createArtistDoc(artistId, { photosCount: 1 }));
      await artistDb.collection(`artists/${artistId}/photos`).doc('photo1').set(createPhotoDoc({ order: 0 }));

      await assertFails(
        db.collection(`artists/${artistId}/photos`).doc('photo1').update({ order: 1 })
      );
    });

    test('cannot update photo with full exceeding 900 KB', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createArtistDoc(artistId, { photosCount: 1 }));
      await db.collection(`artists/${artistId}/photos`).doc('photo1').set(createPhotoDoc({ order: 0 }));

      await assertFails(
        db.collection(`artists/${artistId}/photos`).doc('photo1').update({
          full: firebase.firestore.Blob.fromUint8Array(new Uint8Array(1000 * 1024))
        })
      );
    });

    test('cannot update createdAt field', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createArtistDoc(artistId, { photosCount: 1 }));
      await db.collection(`artists/${artistId}/photos`).doc('photo1').set(createPhotoDoc({ order: 0 }));

      await assertFails(
        db.collection(`artists/${artistId}/photos`).doc('photo1').update({ createdAt: { seconds: 9999999999, nanoseconds: 0 } })
      );
    });
  });

  describe('Write access - delete', () => {
    test('owning artist can delete photo', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createArtistDoc(artistId, { photosCount: 1 }));
      await db.collection(`artists/${artistId}/photos`).doc('photo1').set(createPhotoDoc({ order: 0 }));

      await assertSucceeds(db.collection(`artists/${artistId}/photos`).doc('photo1').delete());
    });

    test('other artist cannot delete photo', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const otherArtist = testEnv.authenticatedContext(otherArtistId);
      const artistDb = artist.firestore();
      const db = otherArtist.firestore();

      await artistDb.doc(`artists/${artistId}`).set(createArtistDoc(artistId, { photosCount: 1 }));
      await artistDb.collection(`artists/${artistId}/photos`).doc('photo1').set(createPhotoDoc({ order: 0 }));

      await assertFails(db.collection(`artists/${artistId}/photos`).doc('photo1').delete());
    });
  });
});