const { initializeTestEnvironment, assertFails, assertSucceeds } = require('@firebase/rules-unit-testing');

const PROJECT_ID = 'dhulia-test';
const RULES_PATH = '../firebase/firestore.rules';

describe('Artist document rules', () => {
  let testEnv;
  let artistId = 'artist123';
  let otherArtistId = 'artist456';
  let customerId = 'customer789';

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
    customerId = 'customer789';
  });

  const createValidArtistDoc = (uid, overrides = {}) => ({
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
    coverThumb: null,
    ...overrides,
  });

  describe('Read access', () => {
    test('owner can read their own artist document', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId));

      await assertSucceeds(db.doc(`artists/${artistId}`).get());
    });

    test('other signed-in user can read non-hidden artist', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const otherUser = testEnv.authenticatedContext(otherArtistId);
      const db = otherUser.firestore();

      await artist.firestore().doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, { hidden: false }));

      await assertSucceeds(db.doc(`artists/${artistId}`).get());
    });

    test('other signed-in user cannot read hidden artist', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const otherUser = testEnv.authenticatedContext(otherArtistId);
      const db = otherUser.firestore();

      await testEnv.withSecurityRulesDisabled(async (context) => {
        await context.firestore().doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, { hidden: true }));
      });

      await assertFails(db.doc(`artists/${artistId}`).get());
    });

    test('owner can read their own hidden artist document', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await testEnv.withSecurityRulesDisabled(async (context) => {
        await context.firestore().doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, { hidden: true }));
      });

      await assertSucceeds(db.doc(`artists/${artistId}`).get());
    });

    test('unauthenticated user cannot read artist document', async () => {
      const db = testEnv.unauthenticatedContext().firestore();

      await assertFails(db.doc(`artists/${artistId}`).get());
    });
  });

  describe('Write access - create', () => {
    test('owner can create artist document with valid data', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertSucceeds(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId)));
    });

    test('other user cannot create artist document for another user', async () => {
      const otherArtist = testEnv.authenticatedContext(otherArtistId);
      const db = otherArtist.firestore();

      await assertFails(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId)));
    });

    test('unauthenticated user cannot create artist document', async () => {
      const db = testEnv.unauthenticatedContext().firestore();

      await assertFails(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId)));
    });

    test('cannot create artist without required fields', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertFails(db.doc(`artists/${artistId}`).set({ name: 'Test' }));
    });

    test('cannot create artist with verified set to true', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertFails(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, { verified: true })));
    });

    test('cannot create artist with hidden set to true', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertFails(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, { hidden: true })));
    });

    test('cannot create artist with empty name', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertFails(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, { name: '' })));
    });

    test('cannot create artist with empty categories', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertFails(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, { categories: [] })));
    });

    test('cannot create artist with empty districts', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertFails(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, { districts: [] })));
    });

    test('cannot create artist with bio exceeding 300 characters', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      const longBio = 'a'.repeat(301);
      await assertFails(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, { bio: longBio })));
    });

    test('cannot create artist with more than 3 video links', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertFails(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, {
        videoLinks: ['https://youtube.com/1', 'https://youtube.com/2', 'https://youtube.com/3', 'https://youtube.com/4']
      })));
    });

    test('cannot create artist with invalid video link (non-https)', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertFails(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, {
        videoLinks: ['http://youtube.com/video']
      })));
    });

    test('cannot create artist with invalid video link (non-allowed domain)', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertFails(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, {
        videoLinks: ['https://vimeo.com/video']
      })));
    });

    test('can create artist with valid youtube.com link', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertSucceeds(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, {
        videoLinks: ['https://youtube.com/watch?v=abc123']
      })));
    });

    test('can create artist with valid m.youtube.com link', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertSucceeds(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, {
        videoLinks: ['https://m.youtube.com/watch?v=abc123']
      })));
    });

    test('can create artist with valid www.youtube.com link', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertSucceeds(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, {
        videoLinks: ['https://www.youtube.com/watch?v=abc123']
      })));
    });

    test('can create artist with valid youtu.be link', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertSucceeds(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, {
        videoLinks: ['https://youtu.be/abc123']
      })));
    });

    test('can create artist with valid instagram.com link', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertSucceeds(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, {
        videoLinks: ['https://instagram.com/p/abc123']
      })));
    });

    test('can create artist with valid facebook.com link', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertSucceeds(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, {
        videoLinks: ['https://facebook.com/video/abc123']
      })));
    });

    test('cannot create artist with youtube.com.evil.com (host not anchored)', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertFails(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, {
        videoLinks: ['https://youtube.com.evil.com/x']
      })));
    });

    test('cannot create artist with evil.com query param youtube.com', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertFails(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, {
        videoLinks: ['https://evil.com/?u=youtube.com']
      })));
    });

    test('cannot create artist with non-positive priceFrom', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertFails(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, { priceFrom: 0 })));
      await assertFails(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, { priceFrom: -100 })));
    });

    test('cannot create artist with nameLower not matching name.lower()', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertFails(db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, {
        name: 'Test Artist',
        nameLower: 'wrong lower'
      })));
    });
  });

  describe('Write access - update', () => {
    test('owner can update artist document with valid data', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId));

      await assertSucceeds(db.doc(`artists/${artistId}`).update({ name: 'Updated Name', nameLower: 'updated name' }));
    });

    test('other user cannot update artist document', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const otherArtist = testEnv.authenticatedContext(otherArtistId);
      const db = otherArtist.firestore();

      await artist.firestore().doc(`artists/${artistId}`).set(createValidArtistDoc(artistId));

      await assertFails(db.doc(`artists/${artistId}`).update({ name: 'Hacked Name' }));
    });

    test('C8: user cannot set their own verified to true', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, { verified: false }));

      await assertFails(db.doc(`artists/${artistId}`).update({ verified: true }));
    });

    test('user cannot set their own hidden to true', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, { hidden: false }));

      await assertFails(db.doc(`artists/${artistId}`).update({ hidden: true }));
    });

    test('user cannot modify ratingSum', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, { ratingSum: 0, ratingCount: 0 }));

      await assertFails(db.doc(`artists/${artistId}`).update({ ratingSum: 100 }));
    });

    test('user cannot modify ratingCount', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId, { ratingSum: 0, ratingCount: 0 }));

      await assertFails(db.doc(`artists/${artistId}`).update({ ratingCount: 10 }));
    });

    test('user cannot update bio to exceed 300 characters', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId));

      const longBio = 'a'.repeat(301);
      await assertFails(db.doc(`artists/${artistId}`).update({ bio: longBio }));
    });

    test('user cannot add more than 3 video links', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId));

      await assertFails(db.doc(`artists/${artistId}`).update({
        videoLinks: ['https://youtube.com/1', 'https://youtube.com/2', 'https://youtube.com/3', 'https://youtube.com/4']
      }));
    });

    test('user cannot update with invalid video link', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId));

      await assertFails(db.doc(`artists/${artistId}`).update({
        videoLinks: ['https://vimeo.com/video']
      }));
    });

    test('user cannot update with empty categories', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId));

      await assertFails(db.doc(`artists/${artistId}`).update({ categories: [] }));
    });

    test('user cannot update with empty districts', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId));

      await assertFails(db.doc(`artists/${artistId}`).update({ districts: [] }));
    });

    test('user cannot update with empty name', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId));

      await assertFails(db.doc(`artists/${artistId}`).update({ name: '' }));
    });

    test('user cannot update with non-positive priceFrom', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId));

      await assertFails(db.doc(`artists/${artistId}`).update({ priceFrom: 0 }));
    });

    test('user cannot update nameLower to not match name', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId));

      await assertFails(db.doc(`artists/${artistId}`).update({ name: 'New Name', nameLower: 'wrong' }));
    });

    test('owner can update unavailableDates', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await db.doc(`artists/${artistId}`).set(createValidArtistDoc(artistId));

      await assertSucceeds(db.doc(`artists/${artistId}`).update({
        unavailableDates: ['2026-12-25']
      }));
    });

    test('other user cannot update unavailableDates', async () => {
      const artist = testEnv.authenticatedContext(artistId);
      const otherArtist = testEnv.authenticatedContext(otherArtistId);
      const db = otherArtist.firestore();

      await artist.firestore().doc(`artists/${artistId}`).set(createValidArtistDoc(artistId));

      await assertFails(db.doc(`artists/${artistId}`).update({
        unavailableDates: ['2026-12-25']
      }));
    });
  });
});
