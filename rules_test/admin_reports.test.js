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
  const otherCustomerId = 'other-customer';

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

    test('user cannot read or update their report, but can delete it', async () => {
      await seedArtist(artistId);
      await seedReport('report1');
      const customer = testEnv.authenticatedContext(customerId);
      const db = customer.firestore();

      await assertFails(db.doc('reports/report1').get());
      await assertFails(
        db.doc('reports/report1').update({ reason: 'spam' }),
      );
      await assertSucceeds(db.doc('reports/report1').delete());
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
    test('artist owner can delete their artist; admin cannot', async () => {
      await seedArtist(artistId);
      await seedAdmin(adminId);
      const owner = testEnv.authenticatedContext(artistId);
      const admin = testEnv.authenticatedContext(adminId);

      await assertSucceeds(owner.firestore().doc(`artists/${artistId}`).delete());
      await assertFails(admin.firestore().doc(`artists/${artistId}`).delete());
    });
  });

  describe('Account deletion rules', () => {
    test('owner can delete their own favourites', async () => {
      await seedArtist(artistId);
      const owner = testEnv.authenticatedContext(artistId);
      await owner
        .firestore()
        .collection('users')
        .doc(artistId)
        .collection('favourites')
        .doc('artist456')
        .set({ addedAt: Timestamp.now() });

      await assertSucceeds(
        owner
          .firestore()
          .collection('users')
          .doc(artistId)
          .collection('favourites')
          .doc('artist456')
          .delete(),
      );
    });

    test('customer can blank personal fields on their bookings', async () => {
      await seedArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer
        .firestore()
        .collection('bookings')
        .doc('booking1')
        .set({
          customerId,
          artistId,
          date: '2027-04-15',
          eventType: 'wedding',
          district: 'kamrup',
          locationText: 'Guwahati',
          customerPhone: '9876543210',
          audienceSize: 200,
          note: 'please come early',
          status: 'pending',
          offeredPrice: null,
          createdAt: Timestamp.now(),
          updatedAt: Timestamp.now(),
        });

      await assertSucceeds(
        customer
          .firestore()
          .collection('bookings')
          .doc('booking1')
          .update({
            customerPhone: '',
            locationText: '',
            note: '',
          }),
      );

      const doc = await customer.firestore().collection('bookings').doc('booking1').get();
      expect(doc.data().customerPhone).toBe('');
      expect(doc.data().locationText).toBe('');
      expect(doc.data().note).toBe('');
      expect(doc.data().status).toBe('pending');
    });

    test('customer cannot blank another customer booking', async () => {
      await seedArtist(artistId);
      const otherCustomer = testEnv.authenticatedContext(otherCustomerId);
      await otherCustomer
        .firestore()
        .collection('bookings')
        .doc('booking2')
        .set({
          customerId: otherCustomerId,
          artistId,
          date: '2027-04-15',
          eventType: 'wedding',
          district: 'kamrup',
          locationText: 'Guwahati',
          customerPhone: '9876543210',
          audienceSize: 200,
          note: 'x',
          status: 'pending',
          offeredPrice: null,
          createdAt: Timestamp.now(),
          updatedAt: Timestamp.now(),
        });

      const customer = testEnv.authenticatedContext(customerId);
      await assertFails(
        customer
          .firestore()
          .collection('bookings')
          .doc('booking2')
          .update({ customerPhone: '', locationText: '', note: '' }),
      );
    });

    test('customer can blank their own review', async () => {
      await seedArtist(artistId);
      await testEnv.withSecurityRulesDisabled(async (context) => {
        await context.firestore().collection('bookings').doc('booking3').set({
          customerId,
          artistId,
          date: '2027-04-15',
          eventType: 'wedding',
          district: 'kamrup',
          locationText: 'Guwahati',
          customerPhone: '9876543210',
          audienceSize: 200,
          note: '',
          status: 'completed',
          offeredPrice: null,
          createdAt: Timestamp.now(),
          updatedAt: Timestamp.now(),
        });
        await context.firestore().collection('reviews').doc('booking3').set({
          bookingId: 'booking3',
          artistId,
          customerId,
          rating: 5,
          text: 'great',
          createdAt: Timestamp.now(),
        });
      });
      const customer = testEnv.authenticatedContext(customerId);

      await assertSucceeds(
        customer
          .firestore()
          .collection('reviews')
          .doc('booking3')
          .update({ customerId: 'deleted_user', text: '' }),
      );

      const admin = testEnv.authenticatedContext(adminId);
      const doc = await admin.firestore().collection('reviews').doc('booking3').get();
      expect(doc.data().text).toBe('');
      expect(doc.data().customerId).toBe('deleted_user');
      expect(doc.data().rating).toBe(5);
    });
  });
});