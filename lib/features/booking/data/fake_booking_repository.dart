import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import '../domain/booking_model.dart';
import '../domain/booking_repository.dart';
import 'package:dhulia/core/utils/write_optimistic.dart';
import 'package:dhulia/core/utils/id_generator.dart';

class FakeBookingRepository implements BookingRepository {
  FakeBookingRepository({FakeFirebaseFirestore? firestore})
      : _firestore = firestore ?? FakeFirebaseFirestore();

  final FakeFirebaseFirestore _firestore;

  static const int _kPageSize = 20;

  DocumentReference<Map<String, dynamic>> _bookingRef(String bookingId) {
    return _firestore.collection('bookings').doc(bookingId);
  }

  @override
  Stream<Booking?> watchBooking(String bookingId) async* {
    Booking? lastBooking;
    try {
      await for (final snapshot in _bookingRef(bookingId).snapshots()) {
        if (!snapshot.exists) {
          yield lastBooking;
        } else {
          lastBooking = Booking.fromMap(snapshot.id, snapshot.data()!);
          yield lastBooking;
        }
      }
    } catch (_) {
      yield lastBooking;
    }
  }

  @override
  Future<Booking?> getBooking(String bookingId) async {
    final snapshot = await _bookingRef(bookingId).get();
    if (!snapshot.exists) return null;
    return Booking.fromMap(snapshot.id, snapshot.data()!);
  }

  @override
  Future<BookingPage> getCustomerBookings({
    required String customerId,
    String? startAfterCursor,
    GetOptions? options,
  }) async {
    Query<Map<String, dynamic>> query = _firestore
        .collection('bookings')
        .where('customerId', isEqualTo: customerId)
        .orderBy('updatedAt', descending: true);

    if (startAfterCursor != null && startAfterCursor.isNotEmpty) {
      final cursorDoc = await _firestore.collection('bookings').doc(startAfterCursor).get();
      if (cursorDoc.exists) {
        query = query.startAfterDocument(cursorDoc);
      }
    }

    query = query.limit(_kPageSize);

    final snapshot = await query.get();
    final bookings = snapshot.docs
        .map((doc) => Booking.fromMap(doc.id, doc.data()))
        .toList();

    return BookingPage(
      bookings: bookings,
      lastCursor: snapshot.docs.isNotEmpty ? snapshot.docs.last.id : null,
      hasMore: snapshot.docs.length == _kPageSize,
    );
  }

  @override
  Future<BookingPage> getArtistBookings({
    required String artistId,
    String? startAfterCursor,
    GetOptions? options,
  }) async {
    Query<Map<String, dynamic>> query = _firestore
        .collection('bookings')
        .where('artistId', isEqualTo: artistId)
        .orderBy('updatedAt', descending: true);

    if (startAfterCursor != null && startAfterCursor.isNotEmpty) {
      final cursorDoc = await _firestore.collection('bookings').doc(startAfterCursor).get();
      if (cursorDoc.exists) {
        query = query.startAfterDocument(cursorDoc);
      }
    }

    query = query.limit(_kPageSize);

    final snapshot = await query.get();
    final bookings = snapshot.docs
        .map((doc) => Booking.fromMap(doc.id, doc.data()))
        .toList();

    return BookingPage(
      bookings: bookings,
      lastCursor: snapshot.docs.isNotEmpty ? snapshot.docs.last.id : null,
      hasMore: snapshot.docs.length == _kPageSize,
    );
  }

  @override
  Future<void> createBooking({
    required String bookingId,
    required Booking booking,
  }) async {
    final data = booking.toMap();
    await _bookingRef(bookingId).set(data);
  }

  @override
  Future<void> updateBookingStatus({
    required String bookingId,
    required BookingStatus newStatus,
    required String actorUid,
    int? offeredPrice,
    String? declineReason,
  }) async {
    final bookingRef = _bookingRef(bookingId);
    final snapshot = await bookingRef.get();
    if (!snapshot.exists) {
      throw ArgumentError('Booking not found');
    }

    final currentBooking = Booking.fromMap(snapshot.id, snapshot.data()!);
    
    if (!BookingStatusValidator.isValidTransition(currentBooking.status, newStatus)) {
      throw BookingValidatorException(
        'Invalid status transition from ${currentBooking.status.value} to ${newStatus.value}',
      );
    }

    final isCustomer = actorUid == currentBooking.customerId;
    final isArtist = actorUid == currentBooking.artistId;

    bool canAct = false;
    if (isCustomer) {
      canAct = BookingStatusValidator.canCustomerAct(currentBooking.status, newStatus);
    } else if (isArtist) {
      canAct = BookingStatusValidator.canArtistAct(currentBooking.status, newStatus);
    }

    if (!canAct) {
      throw BookingValidatorException(
        'Actor $actorUid cannot transition from ${currentBooking.status.value} to ${newStatus.value}',
      );
    }

    final updateData = <String, dynamic>{
      'status': newStatus.value,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (offeredPrice != null) {
      updateData['offeredPrice'] = offeredPrice;
    }
    if (declineReason != null) {
      updateData['declineReason'] = declineReason;
    }

    await bookingRef.update(updateData);
  }

  @override
  Future<List<Booking>> getPendingBookingsForArtistAndDate({
    required String artistId,
    required String date,
  }) async {
    final snapshot = await _firestore
        .collection('bookings')
        .where('artistId', isEqualTo: artistId)
        .where('date', isEqualTo: date)
        .where('status', isEqualTo: BookingStatus.pending.value)
        .get();

    return snapshot.docs
        .map((doc) => Booking.fromMap(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<void> acceptBookingBatch({
    required String bookingId,
    required String artistId,
    required String date,
    required String actorUid,
  }) async {
    // In fake, just update the booking status and artist unavailable dates
    final bookingRef = _bookingRef(bookingId);
    final snapshot = await bookingRef.get();
    if (!snapshot.exists) {
      throw ArgumentError('Booking not found');
    }

    await bookingRef.update({
      'status': BookingStatus.accepted.value,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Update artist unavailable dates
    final artistRef = _firestore.collection('artists').doc(artistId);
    final artistSnapshot = await artistRef.get();
    if (artistSnapshot.exists) {
      final currentDates = (artistSnapshot.data()!['unavailableDates'] as List<dynamic>? ?? []).cast<String>();
      if (!currentDates.contains(date)) {
        currentDates.add(date);
        await artistRef.update({'unavailableDates': currentDates});
      }
    }

    // Decline other pending bookings for same artist and date
    final otherPendingBookings = await _firestore
        .collection('bookings')
        .where('artistId', isEqualTo: artistId)
        .where('date', isEqualTo: date)
        .where('status', isEqualTo: BookingStatus.pending.value)
        .get();

    for (final doc in otherPendingBookings.docs) {
      if (doc.id != bookingId) {
        await doc.reference.update({
          'status': BookingStatus.declined.value,
          'declineReason': 'date_taken',
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    }
  }

  @override
  OptimisticWriteResult<Booking> createBookingOptimistic({
    required Booking booking,
    void Function(Booking)? onSuccess,
    void Function(Exception)? onError,
  }) {
    // For fake, just create the booking synchronously and return a completed result
    final id = const IdGenerator().generate();
    final bookingWithId = booking.copyWith();
    createBooking(bookingId: id, booking: bookingWithId);
    
    // Return a dummy result
    return OptimisticWriteResult<Booking>(
      id: id,
      future: Future.value(),
      onSuccess: onSuccess ?? (_) {},
      onError: onError ?? (_) {},
    );
  }

  Future<void> seedBooking(Booking booking) async {
    await _bookingRef(booking.id).set(booking.toMap());
  }
}
