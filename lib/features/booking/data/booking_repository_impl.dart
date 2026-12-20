import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dhulia/core/errors/app_error.dart';
import 'package:dhulia/core/errors/crashlytics_reporter.dart';
import 'package:dhulia/core/utils/id_generator.dart';
import 'package:dhulia/core/utils/write_optimistic.dart';
import 'package:dhulia/features/booking/domain/booking_model.dart';
import 'package:dhulia/features/booking/domain/booking_repository.dart';

class FirestoreBookingRepository implements BookingRepository {
  static const int _kPageSize = 20;

  FirestoreBookingRepository({
    required this._firestore,
    CrashlyticsReporter? reporter,
    IdGenerator? idGenerator,
  })  : _idGenerator = idGenerator ?? const IdGenerator(),
        _reporter = reporter ?? const NoopCrashlyticsReporter();

  final FirebaseFirestore _firestore;
  final IdGenerator _idGenerator;
  final CrashlyticsReporter _reporter;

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
    } catch (error) {
      _reporter.reportNonFatal(mapFirebaseException(error), screen: 'booking');
      yield lastBooking;
    }
  }

  @override
  Future<Booking?> getBooking(String bookingId) async {
    try {
      final snapshot = await _bookingRef(bookingId).get();
      if (!snapshot.exists) return null;
      return Booking.fromMap(snapshot.id, snapshot.data()!);
    } catch (error) {
      _reporter.reportNonFatal(mapFirebaseException(error), screen: 'booking');
      return null;
    }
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
      final cursorDoc = await _firestore
          .collection('bookings')
          .doc(startAfterCursor)
          .get();
      if (cursorDoc.exists) {
        query = query.startAfterDocument(cursorDoc);
      }
    }

    query = query.limit(_kPageSize);

    QuerySnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await query.get(
        options ?? const GetOptions(source: Source.server),
      );
    } catch (error) {
      _reporter.reportNonFatal(mapFirebaseException(error), screen: 'bookings');
      snapshot = await query.get(const GetOptions(source: Source.cache));
    }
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
      final cursorDoc = await _firestore
          .collection('bookings')
          .doc(startAfterCursor)
          .get();
      if (cursorDoc.exists) {
        query = query.startAfterDocument(cursorDoc);
      }
    }

    query = query.limit(_kPageSize);

    QuerySnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await query.get(
        options ?? const GetOptions(source: Source.server),
      );
    } catch (error) {
      _reporter.reportNonFatal(mapFirebaseException(error), screen: 'bookings');
      snapshot = await query.get(const GetOptions(source: Source.cache));
    }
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
    await reportAppErrors(_reporter, 'booking', () => _bookingRef(bookingId).set(data));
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

    if (!BookingStatusValidator.isValidTransition(
      currentBooking.status,
      newStatus,
    )) {
      throw BookingValidatorException(
        'Invalid status transition from ${currentBooking.status.value} to ${newStatus.value}',
      );
    }

    final isCustomer = actorUid == currentBooking.customerId;
    final isArtist = actorUid == currentBooking.artistId;

    bool canAct = false;
    if (isCustomer) {
      canAct = BookingStatusValidator.canCustomerAct(
        currentBooking.status,
        newStatus,
      );
    } else if (isArtist) {
      canAct = BookingStatusValidator.canArtistAct(
        currentBooking.status,
        newStatus,
      );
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

    await reportAppErrors(
      _reporter,
      'booking',
      () => bookingRef.update(updateData),
    );
  }

  @override
  Future<List<Booking>> getPendingBookingsForArtistAndDate({
    required String artistId,
    required String date,
  }) async {
    return reportAppErrors(_reporter, 'booking', () async {
      final snapshot = await _firestore
          .collection('bookings')
          .where('artistId', isEqualTo: artistId)
          .where('date', isEqualTo: date)
          .where('status', isEqualTo: BookingStatus.pending.value)
          .get();

      return snapshot.docs
          .map((doc) => Booking.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  @override
  OptimisticWriteResult<Booking> createBookingOptimistic({
    required Booking booking,
    void Function(Booking)? onSuccess,
    void Function(Exception)? onError,
  }) {
    return writeOptimisticWithId<Booking>(
      firestore: _firestore,
      collection: 'bookings',
      idGenerator: _idGenerator,
      dataBuilder: (id) => booking.copyWith().toMap(),
      createLocalModel: (id) => booking.copyWith(),
      onSuccess: onSuccess,
      onError: onError,
    );
  }

  OptimisticWriteResult<Booking> updateBookingStatusOptimistic({
    required String bookingId,
    required BookingStatus newStatus,
    required String actorUid,
    int? offeredPrice,
    String? declineReason,
    required Booking Function() createLocalModel,
    void Function(Booking)? onSuccess,
    void Function(Exception)? onError,
  }) {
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

    return writeOptimisticUpdate<Booking>(
      firestore: _firestore,
      collection: 'bookings',
      id: bookingId,
      data: updateData,
      createLocalModel: createLocalModel,
      onSuccess: onSuccess,
      onError: onError,
    );
  }

  @override
  Future<void> acceptBookingBatch({
    required String bookingId,
    required String artistId,
    required String date,
    required String actorUid,
  }) async {
    return reportAppErrors(_reporter, 'booking', () async {
      final batch = _firestore.batch();

      final bookingRef = _bookingRef(bookingId);
      batch.update(bookingRef, {
        'status': BookingStatus.accepted.value,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final artistRef = _firestore.collection('artists').doc(artistId);
      batch.update(artistRef, {
        'unavailableDates': FieldValue.arrayUnion([date]),
      });

      final otherPendingBookings = await _firestore
          .collection('bookings')
          .where('artistId', isEqualTo: artistId)
          .where('date', isEqualTo: date)
          .where('status', isEqualTo: BookingStatus.pending.value)
          .get();

      for (final doc in otherPendingBookings.docs) {
        if (doc.id != bookingId) {
          batch.update(doc.reference, {
            'status': BookingStatus.declined.value,
            'declineReason': 'date_taken',
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }

      await batch.commit();
    });
  }
}
