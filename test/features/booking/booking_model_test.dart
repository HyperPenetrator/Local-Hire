import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dhulia/core/utils/id_generator.dart';
import 'package:dhulia/features/booking/domain/booking_model.dart';
import 'package:dhulia/features/booking/domain/booking_repository.dart';
import 'package:dhulia/features/booking/data/fake_booking_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

class MockUuid extends Mock implements Uuid {}

void main() {
  group('A6: IdGenerator', () {
    late MockUuid mockUuid;
    late IdGenerator generator;

    setUp(() {
      mockUuid = MockUuid();
      generator = IdGenerator(uuid: mockUuid);
    });

    test('generates UUID v4', () {
      when(() => mockUuid.v4()).thenReturn('550e8400-e29b-41d4-a716-446655440000');

      final id = generator.generate();

      expect(id, '550e8400-e29b-41d4-a716-446655440000');
      verify(() => mockUuid.v4()).called(1);
    });

    test('generates unique IDs across 10,000 generations', () {
      final ids = <String>{};
      when(() => mockUuid.v4()).thenAnswer((_) => Uuid().v4());

      for (var i = 0; i < 10000; i++) {
        ids.add(generator.generate());
      }

      expect(ids.length, 10000);
    });

    test('isValidUuid returns true for valid UUID v4', () {
      expect(generator.isValidUuid('550e8400-e29b-41d4-a716-446655440000'), isTrue);
      expect(generator.isValidUuid('6ba7b814-9dad-41d4-a716-446655440000'), isTrue);
    });

    test('isValidUuid returns false for invalid UUID', () {
      expect(generator.isValidUuid('not-a-uuid'), isFalse);
      expect(generator.isValidUuid(''), isFalse);
      expect(generator.isValidUuid('550e8400-e29b-41d4-a716-44665544000'), isFalse);
    });

    test('isValidUuid returns false for non-v4 UUID', () {
      expect(generator.isValidUuid('550e8400-e29b-11d4-a716-446655440000'), isFalse);
      expect(generator.isValidUuid('550e8400-e29b-21d4-a716-446655440000'), isFalse);
    });
  });

  group('A7: Retrying the same booking write twice', () {
    late FakeFirebaseFirestore firestore;
    late FakeBookingRepository repository;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = FakeBookingRepository(firestore: firestore);
    });

    test('creates exactly one booking document', () async {
      final booking = Booking(
        id: 'test-booking-id',
        customerId: 'customer123',
        artistId: 'artist456',
        date: '2026-12-25',
        eventType: 'wedding',
        district: 'kamrup',
        locationText: 'Guwahati',
        customerPhone: '9876543210',
        audienceSize: 100,
        note: 'Test note',
        status: BookingStatus.pending,
        offeredPrice: null,
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
      );

      // First write
      await repository.createBooking(bookingId: booking.id, booking: booking);

      // Second write (retry) with same ID
      await repository.createBooking(bookingId: booking.id, booking: booking);

      // Verify only one document exists
      final snapshot = await firestore.collection('bookings').get();
      expect(snapshot.docs.length, 1);
      expect(snapshot.docs.first.id, 'test-booking-id');
    });
  });

  group('A10: Booking status transition validator', () {
    test('valid transitions pass', () {
      // pending -> accepted/declined/counter_offered/cancelled
      expect(BookingStatusValidator.isValidTransition(BookingStatus.pending, BookingStatus.accepted), isTrue);
      expect(BookingStatusValidator.isValidTransition(BookingStatus.pending, BookingStatus.declined), isTrue);
      expect(BookingStatusValidator.isValidTransition(BookingStatus.pending, BookingStatus.counterOffered), isTrue);
      expect(BookingStatusValidator.isValidTransition(BookingStatus.pending, BookingStatus.cancelled), isTrue);

      // accepted -> completed/cancelled
      expect(BookingStatusValidator.isValidTransition(BookingStatus.accepted, BookingStatus.completed), isTrue);
      expect(BookingStatusValidator.isValidTransition(BookingStatus.accepted, BookingStatus.cancelled), isTrue);

      // counter_offered -> accepted/declined/cancelled
      expect(BookingStatusValidator.isValidTransition(BookingStatus.counterOffered, BookingStatus.accepted), isTrue);
      expect(BookingStatusValidator.isValidTransition(BookingStatus.counterOffered, BookingStatus.declined), isTrue);
      expect(BookingStatusValidator.isValidTransition(BookingStatus.counterOffered, BookingStatus.cancelled), isTrue);

      // Same status is valid (no-op)
      expect(BookingStatusValidator.isValidTransition(BookingStatus.pending, BookingStatus.pending), isTrue);
      expect(BookingStatusValidator.isValidTransition(BookingStatus.accepted, BookingStatus.accepted), isTrue);
    });

    test('invalid transitions throw', () {
      // pending -> completed (invalid)
      expect(BookingStatusValidator.isValidTransition(BookingStatus.pending, BookingStatus.completed), isFalse);

      // accepted -> pending (invalid)
      expect(BookingStatusValidator.isValidTransition(BookingStatus.accepted, BookingStatus.pending), isFalse);

      // accepted -> counter_offered (invalid)
      expect(BookingStatusValidator.isValidTransition(BookingStatus.accepted, BookingStatus.counterOffered), isFalse);

      // declined -> any (invalid)
      expect(BookingStatusValidator.isValidTransition(BookingStatus.declined, BookingStatus.pending), isFalse);
      expect(BookingStatusValidator.isValidTransition(BookingStatus.declined, BookingStatus.accepted), isFalse);

      // completed -> any (invalid)
      expect(BookingStatusValidator.isValidTransition(BookingStatus.completed, BookingStatus.cancelled), isFalse);
      expect(BookingStatusValidator.isValidTransition(BookingStatus.completed, BookingStatus.pending), isFalse);

      // cancelled -> any (invalid)
      expect(BookingStatusValidator.isValidTransition(BookingStatus.cancelled, BookingStatus.pending), isFalse);
      expect(BookingStatusValidator.isValidTransition(BookingStatus.cancelled, BookingStatus.accepted), isFalse);
    });

    test('customer can act on valid transitions', () {
      // Customer can cancel pending
      expect(BookingStatusValidator.canCustomerAct(BookingStatus.pending, BookingStatus.cancelled), isTrue);

      // Customer can complete accepted
      expect(BookingStatusValidator.canCustomerAct(BookingStatus.accepted, BookingStatus.completed), isTrue);

      // Customer can cancel accepted
      expect(BookingStatusValidator.canCustomerAct(BookingStatus.accepted, BookingStatus.cancelled), isTrue);

      // Customer can accept counter offer
      expect(BookingStatusValidator.canCustomerAct(BookingStatus.counterOffered, BookingStatus.accepted), isTrue);

      // Customer can decline counter offer
      expect(BookingStatusValidator.canCustomerAct(BookingStatus.counterOffered, BookingStatus.declined), isTrue);

      // Customer can cancel counter offered
      expect(BookingStatusValidator.canCustomerAct(BookingStatus.counterOffered, BookingStatus.cancelled), isTrue);
    });

    test('customer cannot act on invalid transitions', () {
      // Customer cannot accept pending
      expect(BookingStatusValidator.canCustomerAct(BookingStatus.pending, BookingStatus.accepted), isFalse);

      // Customer cannot decline pending
      expect(BookingStatusValidator.canCustomerAct(BookingStatus.pending, BookingStatus.declined), isFalse);

      // Customer cannot counter offer pending
      expect(BookingStatusValidator.canCustomerAct(BookingStatus.pending, BookingStatus.counterOffered), isFalse);
    });

    test('artist can act on valid transitions', () {
      // Artist can accept pending
      expect(BookingStatusValidator.canArtistAct(BookingStatus.pending, BookingStatus.accepted), isTrue);

      // Artist can decline pending
      expect(BookingStatusValidator.canArtistAct(BookingStatus.pending, BookingStatus.declined), isTrue);

      // Artist can counter offer pending
      expect(BookingStatusValidator.canArtistAct(BookingStatus.pending, BookingStatus.counterOffered), isTrue);

      // Artist can complete accepted
      expect(BookingStatusValidator.canArtistAct(BookingStatus.accepted, BookingStatus.completed), isTrue);

      // Artist can cancel accepted
      expect(BookingStatusValidator.canArtistAct(BookingStatus.accepted, BookingStatus.cancelled), isTrue);

      // Artist can accept counter offer
      expect(BookingStatusValidator.canArtistAct(BookingStatus.counterOffered, BookingStatus.accepted), isTrue);

      // Artist can decline counter offer
      expect(BookingStatusValidator.canArtistAct(BookingStatus.counterOffered, BookingStatus.declined), isTrue);

      // Artist can cancel counter offered
      expect(BookingStatusValidator.canArtistAct(BookingStatus.counterOffered, BookingStatus.cancelled), isTrue);
    });

    test('artist cannot act on invalid transitions', () {
      // Artist cannot cancel pending
      expect(BookingStatusValidator.canArtistAct(BookingStatus.pending, BookingStatus.cancelled), isFalse);
    });

    test('getDeclineReason returns correct reason', () {
      expect(BookingStatusValidator.getDeclineReason(BookingStatus.pending, BookingStatus.declined), 'declined');
      expect(BookingStatusValidator.getDeclineReason(BookingStatus.counterOffered, BookingStatus.declined), 'declined');
      expect(BookingStatusValidator.getDeclineReason(BookingStatus.pending, BookingStatus.accepted), isNull);
      expect(BookingStatusValidator.getDeclineReason(BookingStatus.accepted, BookingStatus.cancelled), isNull);
    });
  });

  group('FakeBookingRepository', () {
    late FakeFirebaseFirestore firestore;
    late FakeBookingRepository repository;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = FakeBookingRepository(firestore: firestore);
    });

    test('createBooking creates document with all fields', () async {
      final booking = Booking(
        id: 'booking123',
        customerId: 'customer123',
        artistId: 'artist456',
        date: '2026-12-25',
        eventType: 'wedding',
        district: 'kamrup',
        locationText: 'Guwahati',
        customerPhone: '9876543210',
        audienceSize: 100,
        note: 'Test note',
        status: BookingStatus.pending,
        offeredPrice: null,
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
      );

      await repository.createBooking(bookingId: booking.id, booking: booking);

      final doc = await firestore.collection('bookings').doc(booking.id).get();
      expect(doc.exists, isTrue);
      expect(doc.data()!['customerId'], 'customer123');
      expect(doc.data()!['artistId'], 'artist456');
      expect(doc.data()!['status'], 'pending');
    });

    test('watchBooking emits booking data', () async {
      final booking = Booking(
        id: 'booking123',
        customerId: 'customer123',
        artistId: 'artist456',
        date: '2026-12-25',
        eventType: 'wedding',
        district: 'kamrup',
        locationText: 'Guwahati',
        customerPhone: '9876543210',
        audienceSize: 100,
        note: 'Test note',
        status: BookingStatus.pending,
        offeredPrice: null,
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
      );

      await firestore.collection('bookings').doc(booking.id).set(booking.toMap());

      final stream = repository.watchBooking(booking.id);
      final emitted = await stream.first;
      expect(emitted, isNotNull);
      expect(emitted!.id, 'booking123');
      expect(emitted.customerId, 'customer123');
    });

    test('getBooking returns null for non-existent booking', () async {
      final result = await repository.getBooking('nonexistent');
      expect(result, isNull);
    });

    test('getCustomerBookings returns bookings for customer', () async {
      final booking1 = Booking(
        id: 'booking1',
        customerId: 'customer123',
        artistId: 'artist456',
        date: '2026-12-25',
        eventType: 'wedding',
        district: 'kamrup',
        locationText: 'Guwahati',
        customerPhone: '9876543210',
        audienceSize: 100,
        note: 'Test note',
        status: BookingStatus.pending,
        offeredPrice: null,
        createdAt: Timestamp.fromDate(DateTime(2026, 1, 1)),
        updatedAt: Timestamp.fromDate(DateTime(2026, 1, 1)),
      );

      final booking2 = Booking(
        id: 'booking2',
        customerId: 'customer123',
        artistId: 'artist789',
        date: '2026-12-26',
        eventType: 'bihu_function',
        district: 'kamrup',
        locationText: 'Guwahati',
        customerPhone: '9876543210',
        audienceSize: 200,
        note: 'Test note 2',
        status: BookingStatus.accepted,
        offeredPrice: 8000,
        createdAt: Timestamp.fromDate(DateTime(2026, 1, 2)),
        updatedAt: Timestamp.fromDate(DateTime(2026, 1, 2)),
      );

      await firestore.collection('bookings').doc(booking1.id).set(booking1.toMap());
      await firestore.collection('bookings').doc(booking2.id).set(booking2.toMap());

      final page = await repository.getCustomerBookings(customerId: 'customer123');
      expect(page.bookings.length, 2);
      // Should be ordered by updatedAt descending
      expect(page.bookings.first.id, 'booking2');
      expect(page.bookings.last.id, 'booking1');
    });

    test('getArtistBookings returns bookings for artist', () async {
      final booking = Booking(
        id: 'booking1',
        customerId: 'customer123',
        artistId: 'artist456',
        date: '2026-12-25',
        eventType: 'wedding',
        district: 'kamrup',
        locationText: 'Guwahati',
        customerPhone: '9876543210',
        audienceSize: 100,
        note: 'Test note',
        status: BookingStatus.pending,
        offeredPrice: null,
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
      );

      await firestore.collection('bookings').doc(booking.id).set(booking.toMap());

      final page = await repository.getArtistBookings(artistId: 'artist456');
      expect(page.bookings.length, 1);
      expect(page.bookings.first.id, 'booking1');
    });

    test('updateBookingStatus throws for invalid transition', () async {
      final booking = Booking(
        id: 'booking123',
        customerId: 'customer123',
        artistId: 'artist456',
        date: '2026-12-25',
        eventType: 'wedding',
        district: 'kamrup',
        locationText: 'Guwahati',
        customerPhone: '9876543210',
        audienceSize: 100,
        note: 'Test note',
        status: BookingStatus.pending,
        offeredPrice: null,
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
      );

      await firestore.collection('bookings').doc(booking.id).set(booking.toMap());

      // Customer trying to accept (invalid)
      expect(
        () => repository.updateBookingStatus(
          bookingId: booking.id,
          newStatus: BookingStatus.accepted,
          actorUid: 'customer123',
        ),
        throwsA(isA<BookingValidatorException>()),
      );
    });

    test('updateBookingStatus throws for unauthorized actor', () async {
      final booking = Booking(
        id: 'booking123',
        customerId: 'customer123',
        artistId: 'artist456',
        date: '2026-12-25',
        eventType: 'wedding',
        district: 'kamrup',
        locationText: 'Guwahati',
        customerPhone: '9876543210',
        audienceSize: 100,
        note: 'Test note',
        status: BookingStatus.pending,
        offeredPrice: null,
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
      );

      await firestore.collection('bookings').doc(booking.id).set(booking.toMap());

      // Third party trying to cancel
      expect(
        () => repository.updateBookingStatus(
          bookingId: booking.id,
          newStatus: BookingStatus.cancelled,
          actorUid: 'thirdparty',
        ),
        throwsA(isA<BookingValidatorException>()),
      );
    });

    test('getPendingBookingsForArtistAndDate returns pending bookings', () async {
      final booking1 = Booking(
        id: 'booking1',
        customerId: 'customer123',
        artistId: 'artist456',
        date: '2026-12-25',
        eventType: 'wedding',
        district: 'kamrup',
        locationText: 'Guwahati',
        customerPhone: '9876543210',
        audienceSize: 100,
        note: 'Test note',
        status: BookingStatus.pending,
        offeredPrice: null,
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
      );

      final booking2 = Booking(
        id: 'booking2',
        customerId: 'customer789',
        artistId: 'artist456',
        date: '2026-12-25',
        eventType: 'bihu_function',
        district: 'kamrup',
        locationText: 'Guwahati',
        customerPhone: '9876543210',
        audienceSize: 200,
        note: 'Test note 2',
        status: BookingStatus.pending,
        offeredPrice: null,
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
      );

      final booking3 = Booking(
        id: 'booking3',
        customerId: 'customer999',
        artistId: 'artist456',
        date: '2026-12-26',
        eventType: 'puja',
        district: 'kamrup',
        locationText: 'Guwahati',
        customerPhone: '9876543210',
        audienceSize: 50,
        note: 'Test note 3',
        status: BookingStatus.pending,
        offeredPrice: null,
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
      );

      await firestore.collection('bookings').doc(booking1.id).set(booking1.toMap());
      await firestore.collection('bookings').doc(booking2.id).set(booking2.toMap());
      await firestore.collection('bookings').doc(booking3.id).set(booking3.toMap());

      final bookings = await repository.getPendingBookingsForArtistAndDate(
        artistId: 'artist456',
        date: '2026-12-25',
      );

      expect(bookings.length, 2);
      expect(bookings.map((b) => b.id).toSet(), {'booking1', 'booking2'});
    });

    test('seedBooking creates document for testing', () async {
      final booking = Booking(
        id: 'booking123',
        customerId: 'customer123',
        artistId: 'artist456',
        date: '2026-12-25',
        eventType: 'wedding',
        district: 'kamrup',
        locationText: 'Guwahati',
        customerPhone: '9876543210',
        audienceSize: 100,
        note: 'Test note',
        status: BookingStatus.pending,
        offeredPrice: null,
        createdAt: Timestamp.now(),
        updatedAt: Timestamp.now(),
      );

      await repository.seedBooking(booking);

      final doc = await firestore.collection('bookings').doc(booking.id).get();
      expect(doc.exists, isTrue);
      expect(doc.data()!['customerId'], 'customer123');
    });
  });
}
