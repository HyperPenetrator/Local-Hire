const { initializeTestEnvironment, assertFails, assertSucceeds } = require('@firebase/rules-unit-testing');

const PROJECT_ID = 'dhulia-test';
const RULES_PATH = '../firebase/firestore.rules';

describe('Booking document rules', () => {
  let testEnv;
  let customerId = 'customer123';
  let artistId = 'artist456';
  let otherCustomerId = 'customer789';
  let otherArtistId = 'artist999';
  let bookingId = 'booking123';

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
    customerId = 'customer123';
    artistId = 'artist456';
    otherCustomerId = 'customer789';
    otherArtistId = 'artist999';
    bookingId = 'booking123';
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

  const createValidBookingDoc = (overrides = {}) => ({
    customerId: customerId,
    artistId: artistId,
    date: '2026-12-25',
    eventType: 'wedding',
    district: 'kamrup',
    locationText: 'Guwahati',
    customerPhone: '9876543210',
    audienceSize: 100,
    note: 'Please arrive early',
    status: 'pending',
    offeredPrice: null,
    createdAt: new Date(),
    updatedAt: new Date(),
    ...overrides,
  });

  const setupArtist = async (uid) => {
    const artist = testEnv.authenticatedContext(uid);
    await artist.firestore().doc(`artists/${uid}`).set(createValidArtistDoc(uid));
    return artist;
  };

  describe('C1: Customer creates booking with their own customerId', () => {
    test('allowed', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      const db = customer.firestore();

      await assertSucceeds(db.doc(`bookings/${bookingId}`).set(createValidBookingDoc()));
    });
  });

  describe('C2: Customer creates booking with someone else customerId', () => {
    test('denied', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      const db = customer.firestore();

      await assertFails(db.doc(`bookings/${bookingId}`).set(createValidBookingDoc({ customerId: otherCustomerId })));
    });
  });

  describe('C3: Artist accepts a booking addressed to them', () => {
    test('allowed', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      const artist = testEnv.authenticatedContext(artistId);
      const db = artist.firestore();

      await assertSucceeds(db.doc(`bookings/${bookingId}`).update({ status: 'accepted', updatedAt: new Date() }));
    });
  });

  describe('C4: Artist accepts a booking addressed to another artist', () => {
    test('denied', async () => {
      await setupArtist(artistId);
      await setupArtist(otherArtistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc({ artistId: artistId }));

      const otherArtist = testEnv.authenticatedContext(otherArtistId);
      const db = otherArtist.firestore();

      await assertFails(db.doc(`bookings/${bookingId}`).update({ status: 'accepted', updatedAt: new Date() }));
    });
  });

  describe('C5: Invalid status jump (pending to completed)', () => {
    test('customer denied', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertFails(customer.firestore().doc(`bookings/${bookingId}`).update({ status: 'completed', updatedAt: new Date() }));
    });

    test('artist denied', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertFails(testEnv.authenticatedContext(artistId).firestore().doc(`bookings/${bookingId}`).update({ status: 'completed', updatedAt: new Date() }));
    });
  });

  describe('C9: Queued writes replayed after long offline period', () => {
    test('rules evaluated at sync time - customer cannot create booking as another user', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      const db = customer.firestore();

      // This simulates a queued write that would be replayed
      await assertFails(db.doc(`bookings/${bookingId}`).set(createValidBookingDoc({ customerId: otherCustomerId })));
    });

    test('rules evaluated at sync time - invalid status transition rejected', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      // Simulate queued write with invalid transition
      await assertFails(customer.firestore().doc(`bookings/${bookingId}`).update({ status: 'completed', updatedAt: new Date() }));
    });
  });

  describe('C10: Third user reads someone else booking', () => {
    test('denied', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      const thirdUser = testEnv.authenticatedContext(otherCustomerId);
      const db = thirdUser.firestore();

      await assertFails(db.doc(`bookings/${bookingId}`).get());
    });
  });

  describe('Read access', () => {
    test('customer can read their own booking', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertSucceeds(customer.firestore().doc(`bookings/${bookingId}`).get());
    });

    test('artist can read their booking', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertSucceeds(testEnv.authenticatedContext(artistId).firestore().doc(`bookings/${bookingId}`).get());
    });

    test('unauthenticated user cannot read booking', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertFails(testEnv.unauthenticatedContext().firestore().doc(`bookings/${bookingId}`).get());
    });
  });

  describe('Valid customer transitions', () => {
    test('customer can cancel pending booking', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertSucceeds(customer.firestore().doc(`bookings/${bookingId}`).update({ status: 'cancelled', updatedAt: new Date() }));
    });

    test('customer can complete accepted booking after event date', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc({ status: 'accepted' }));

      await assertSucceeds(customer.firestore().doc(`bookings/${bookingId}`).update({ status: 'completed', updatedAt: new Date() }));
    });

    test('customer can cancel accepted booking', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc({ status: 'accepted' }));

      await assertSucceeds(customer.firestore().doc(`bookings/${bookingId}`).update({ status: 'cancelled', updatedAt: new Date() }));
    });

    test('customer can accept counter offer', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc({ status: 'counter_offered', offeredPrice: 8000 }));

      await assertSucceeds(customer.firestore().doc(`bookings/${bookingId}`).update({ status: 'accepted', updatedAt: new Date() }));
    });

    test('customer can decline counter offer', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc({ status: 'counter_offered', offeredPrice: 8000 }));

      await assertSucceeds(customer.firestore().doc(`bookings/${bookingId}`).update({ status: 'declined', updatedAt: new Date() }));
    });

    test('customer can cancel counter offered booking', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc({ status: 'counter_offered', offeredPrice: 8000 }));

      await assertSucceeds(customer.firestore().doc(`bookings/${bookingId}`).update({ status: 'cancelled', updatedAt: new Date() }));
    });
  });

  describe('Valid artist transitions', () => {
    test('artist can accept pending booking', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertSucceeds(testEnv.authenticatedContext(artistId).firestore().doc(`bookings/${bookingId}`).update({ status: 'accepted', updatedAt: new Date() }));
    });

    test('artist can decline pending booking', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertSucceeds(testEnv.authenticatedContext(artistId).firestore().doc(`bookings/${bookingId}`).update({ status: 'declined', updatedAt: new Date() }));
    });

    test('artist can counter offer pending booking', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertSucceeds(testEnv.authenticatedContext(artistId).firestore().doc(`bookings/${bookingId}`).update({ status: 'counter_offered', offeredPrice: 8000, updatedAt: new Date() }));
    });

    test('artist can complete accepted booking after event date', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc({ status: 'accepted' }));

      await assertSucceeds(testEnv.authenticatedContext(artistId).firestore().doc(`bookings/${bookingId}`).update({ status: 'completed', updatedAt: new Date() }));
    });

    test('artist can cancel accepted booking', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc({ status: 'accepted' }));

      await assertSucceeds(testEnv.authenticatedContext(artistId).firestore().doc(`bookings/${bookingId}`).update({ status: 'cancelled', updatedAt: new Date() }));
    });

    test('artist can accept counter offered booking', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc({ status: 'counter_offered', offeredPrice: 8000 }));

      await assertSucceeds(testEnv.authenticatedContext(artistId).firestore().doc(`bookings/${bookingId}`).update({ status: 'accepted', updatedAt: new Date() }));
    });

    test('artist can decline counter offered booking', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc({ status: 'counter_offered', offeredPrice: 8000 }));

      await assertSucceeds(testEnv.authenticatedContext(artistId).firestore().doc(`bookings/${bookingId}`).update({ status: 'declined', updatedAt: new Date() }));
    });

    test('artist can cancel counter offered booking', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc({ status: 'counter_offered', offeredPrice: 8000 }));

      await assertSucceeds(testEnv.authenticatedContext(artistId).firestore().doc(`bookings/${bookingId}`).update({ status: 'cancelled', updatedAt: new Date() }));
    });
  });

  describe('Invalid transitions', () => {
    test('customer cannot accept pending booking', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertFails(customer.firestore().doc(`bookings/${bookingId}`).update({ status: 'accepted', updatedAt: new Date() }));
    });

    test('customer cannot decline pending booking', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertFails(customer.firestore().doc(`bookings/${bookingId}`).update({ status: 'declined', updatedAt: new Date() }));
    });

    test('customer cannot counter offer pending booking', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertFails(customer.firestore().doc(`bookings/${bookingId}`).update({ status: 'counter_offered', offeredPrice: 8000, updatedAt: new Date() }));
    });

    test('artist cannot cancel pending booking', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertFails(testEnv.authenticatedContext(artistId).firestore().doc(`bookings/${bookingId}`).update({ status: 'cancelled', updatedAt: new Date() }));
    });

    test('no transitions from declined', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc({ status: 'declined' }));

      await assertFails(customer.firestore().doc(`bookings/${bookingId}`).update({ status: 'pending', updatedAt: new Date() }));
      await assertFails(testEnv.authenticatedContext(artistId).firestore().doc(`bookings/${bookingId}`).update({ status: 'pending', updatedAt: new Date() }));
    });

    test('no transitions from completed', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc({ status: 'completed' }));

      await assertFails(customer.firestore().doc(`bookings/${bookingId}`).update({ status: 'cancelled', updatedAt: new Date() }));
      await assertFails(testEnv.authenticatedContext(artistId).firestore().doc(`bookings/${bookingId}`).update({ status: 'cancelled', updatedAt: new Date() }));
    });

    test('no transitions from cancelled', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc({ status: 'cancelled' }));

      await assertFails(customer.firestore().doc(`bookings/${bookingId}`).update({ status: 'pending', updatedAt: new Date() }));
      await assertFails(testEnv.authenticatedContext(artistId).firestore().doc(`bookings/${bookingId}`).update({ status: 'pending', updatedAt: new Date() }));
    });
  });

  describe('Field protection', () => {
    test('cannot change customerId after creation', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertFails(customer.firestore().doc(`bookings/${bookingId}`).update({ customerId: otherCustomerId }));
    });

    test('cannot change artistId after creation', async () => {
      await setupArtist(artistId);
      await setupArtist(otherArtistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertFails(customer.firestore().doc(`bookings/${bookingId}`).update({ artistId: otherArtistId }));
    });

    test('cannot change date after creation', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertFails(customer.firestore().doc(`bookings/${bookingId}`).update({ date: '2026-12-26' }));
    });

    test('cannot change eventType after creation', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertFails(customer.firestore().doc(`bookings/${bookingId}`).update({ eventType: 'puja' }));
    });

    test('can change offeredPrice', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertSucceeds(testEnv.authenticatedContext(artistId).firestore().doc(`bookings/${bookingId}`).update({ offeredPrice: 7000, updatedAt: new Date() }));
    });

    test('can change declineReason', async () => {
      await setupArtist(artistId);
      const customer = testEnv.authenticatedContext(customerId);
      await customer.firestore().doc(`bookings/${bookingId}`).set(createValidBookingDoc());

      await assertSucceeds(testEnv.authenticatedContext(artistId).firestore().doc(`bookings/${bookingId}`).update({ status: 'declined', declineReason: 'date_taken', updatedAt: new Date() }));
    });
  });
});
