const { initializeTestEnvironment, assertFails, assertSucceeds } = require('@firebase/rules-unit-testing');
const { Timestamp } = require('./node_modules/@firebase/firestore-compat/node_modules/@firebase/firestore');

const PROJECT_ID = 'dhulia-test';
const RULES_PATH = '../firebase/firestore.rules';

describe('Admin and report rules', () => {
  let testEnv;
  const adminId = 'admin123';
  const secondAdminId = 'admin456';
  const artistId = 'artist123';
  const otherArtistId = 'artist456';
  const customerId = 'customer789';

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

  async function seedArtist(uid, overrides) {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().doc(`artists/${uid}`).set(
        createValidArtistDoc(uid, overrides),
      );
    });
  }

  async function seedAdmin(uid) {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().doc(`admins/${uid}`).set({});
    });
  }

  async function seedReport(reportId, overrides = {}) {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().doc(`reports/${reportId}`).set({
        artistId,
        reporterId: customerId,
        reason: 'harassment',
        createdAt: Timestamp.now(),
        ...overrides,
      });
    });
  }

  describe('Admin artists verification', () => {
    test('C8: non-admin cannot change another artist verified or hidden', async () => {
      await seedArtist(artistId, { verified: false, hidden: false });
      const customer = testEnv.authenticatedContext(customerId);
      const db = customer.firestore();

      await assertFails(
        db.doc(`artists/${artistId}`).update({ verified: true }),
      );
      await assertFails(
        db.doc(`artists/${artistId}`).update({ hidden: true }),
      );
    });

    test('C8: non-admin cannot change their own artist verified or hidden', async () => {
      await seedArtist(customerId, { verified: false, hidden: false });
      const customer = testEnv.authenticatedContext(customerId);
      const db = customer.firestore();

      await assertFails(
        db.doc(`artists/${customerId}`).update({ verified: true }),
      );
      await assertFails(
        db.doc(`artists/${customerId}`).update({ hidden: true }),
      );
    });

    test('admin can change verified and hidden on any artist', async () => {
      await seedArtist(artistId, { verified: false, hidden: false });
      await seedAdmin(adminId);
      const admin = testEnv.authenticatedContext(adminId);
      const db = admin.firestore();

      await assertSucceeds(
        db.doc(`artists/${artistId}`).update({ verified: true }),
      );
      await assertSucceeds(
        db.doc(`artists/${artistId}`).update({ hidden: true }),
      );
    });

    test('admin cannot change unrelated artist fields', async () => {
      await seedArtist(artistId, { verified: false, hidden: false, name: 'Old Name' });
      await seedAdmin(adminId);
      const admin = testEnv.authenticatedContext(adminId);
      const db = admin.firestore();

      await assertFails(
        db.doc(`artists/${artistId}`).update({ name: 'Hacked Name' }),
      );
    });

    test('admin can read a hidden artist', async () => {
      await seedArtist(artistId, { hidden: true });
      await seedAdmin(adminId);
      const admin = testEnv.authenticatedContext(adminId);
      const db = admin.firestore();

      await assertSucceeds(db.doc(`artists/${artistId}`).get());
    });

    test('non-admin cannot read a hidden artist', async () => {
      await seedArtist(artistId, { hidden: true });
      const customer = testEnv.authenticatedContext(customerId);
      const db = customer.firestore();

      await assertFails(db.doc(`artists/${artistId}`).get());
    });

    test('discovery query excluding hidden returns only visible artists', async () => {
      await seedArtist(artistId, { hidden: false });
      await seedArtist(otherArtistId, { hidden: true });
      const customer = testEnv.authenticatedContext(customerId);
      const db = customer.firestore();

      const snapshot = await db
          .collection('artists')
          .where('hidden', '==', false)
          .get();

      expect(snapshot.docs.map((doc) => doc.id)).toContain(artistId)
      expect(snapshot.docs.map((doc) => doc.id)).not.toContain(otherArtistId)
    });

    test('admin can list hidden artists', async () => {
      await seedArtist(artistId, { hidden: false });
      await seedArtist(otherArtistId, { hidden: true });
      await seedAdmin(adminId);
      const admin = testEnv.authenticatedContext(adminId);
      const db = admin.firestore();

      const snapshot = await db
          .collection('artists')
          .where('hidden', '==', true)
          .get();

      expect(snapshot.docs.map((doc) => doc.id)).toContain(otherArtistId)
      expect(snapshot.docs.map((doc) => doc.id)).not.toContain(artistId)
    });
  });

  describe('Admins collection', () => {
    test('user can read their own admin document', async () => {
      await seedAdmin(customerId);
      const customer = testEnv.authenticatedContext(customerId);
      const db = customer.firestore();

      await assertSucceeds(db.doc(`admins/${customerId}`).get());
    });

    test('user cannot read another admin document', async () => {
      await seedAdmin(adminId);
      const customer = testEnv.authenticatedContext(customerId);
      const db = customer.firestore();

      await assertFails(db.doc(`admins/${adminId}`).get());
    });

    test('admin cannot update or delete their own admin document', async () => {
      await seedAdmin(adminId);
      const admin = testEnv.authenticatedContext(adminId);
      const db = admin.firestore();

      await assertFails(
        db.doc(`admins/${adminId}`).update({ note: 'tamper' }),
      );
      await assertFails(
        db.doc(`admins/${adminId}`).delete(),
      );
    });

    test('customer cannot create an admin document', async () => {
      const customer = testEnv.authenticatedContext(customerId);
      const db = customer.firestore();

      await assertFails(
        db.doc(`admins/${customerId}`).set({}),
      );
    });
  });

  describe('Reports', () => {
    test('user can create a report', async () => {
      await seedArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      const db = customer.firestore();

      await assertSucceeds(
        db.doc(`reports/${customerId}-report-1`).set({
          artistId,
          reporterId: customerId,
          reason: 'harassment',
          createdAt: Timestamp.now(),
        }),
      );

      const admin = testEnv.authenticatedContext(adminId);
      await seedAdmin(adminId);
      await assertSucceeds(
        admin.firestore().doc(`reports/${customerId}-report-1`).get(),
      );
    });

    test('user cannot read, update or delete their report', async () => {
      await seedArtist(artistId);
      await seedReport('report1');
      const customer = testEnv.authenticatedContext(customerId);
      const db = customer.firestore();

      await assertFails(db.doc('reports/report1').get());
      await assertFails(
        db.doc('reports/report1').update({ reason: 'spam' }),
      );
      await assertFails(db.doc('reports/report1').delete());
    });

    test('non-admin cannot list reports', async () => {
      await seedReport('report1');
      const customer = testEnv.authenticatedContext(customerId);
      const db = customer.firestore();

      await assertFails(db.collection('reports').get());
    });

    test('admin can list reports', async () => {
      await seedReport('report1');
      await seedAdmin(adminId);
      const admin = testEnv.authenticatedContext(adminId);
      const db = admin.firestore();

      await assertSucceeds(db.collection('reports').get());
    });

    test('customer cannot create a report for another reporter', async () => {
      await seedArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      const db = customer.firestore();

      await assertFails(
        db.doc(`reports/${customerId}-report-2`).set({
          artistId,
          reporterId: 'someone-else',
          reason: 'spam',
          createdAt: Timestamp.now(),
        }),
      );
    });

    test('report note is capped at 200 characters', async () => {
      await seedArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      const db = customer.firestore();

      await assertSucceeds(
        db.doc(`reports/${customerId}-report-3`).set({
          artistId,
          reporterId: customerId,
          reason: 'spam',
          note: 'a'.repeat(200),
          createdAt: Timestamp.now(),
        }),
      );
      await assertFails(
        db.doc(`reports/${customerId}-report-4`).set({
          artistId,
          reporterId: customerId,
          reason: 'spam',
          note: 'a'.repeat(201),
          createdAt: Timestamp.now(),
        }),
      );
    });

    test('report with an extra field is rejected', async () => {
      await seedArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      const db = customer.firestore();

      await assertFails(
        db.doc(`reports/${customerId}-report-5`).set({
          artistId,
          reporterId: customerId,
          reason: 'spam',
          status: 'open',
          createdAt: Timestamp.now(),
        }),
      );
    });

    test('report without a reason is rejected', async () => {
      await seedArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      const db = customer.firestore();

      await assertFails(
        db.doc(`reports/${customerId}-report-6`).set({
          artistId,
          reporterId: customerId,
          createdAt: Timestamp.now(),
        }),
      );
    });
  });

  describe('Artist deletion', () => {
    test('nobody can delete an artist', async () => {
      await seedArtist(artistId);
      await seedAdmin(adminId);
      const owner = testEnv.authenticatedContext(artistId);
      const admin = testEnv.authenticatedContext(adminId);

      await assertFails(owner.firestore().doc(`artists/${artistId}`).delete());
      await assertFails(admin.firestore().doc(`artists/${artistId}`).delete());
    });
  });
});