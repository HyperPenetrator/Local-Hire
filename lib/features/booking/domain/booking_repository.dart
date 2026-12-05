import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dhulia/core/utils/write_optimistic.dart';
import 'package:dhulia/features/booking/domain/booking_model.dart';

class BookingPage {
  const BookingPage({
    required this.bookings,
    required this.lastCursor,
    required this.hasMore,
  });

  final List<Booking> bookings;
  final String? lastCursor;
  final bool hasMore;
}

abstract class BookingRepository {
  Stream<Booking?> watchBooking(String bookingId);

  Future<Booking?> getBooking(String bookingId);

  Future<BookingPage> getCustomerBookings({
    required String customerId,
    String? startAfterCursor,
    GetOptions? options,
  });

  Future<BookingPage> getArtistBookings({
    required String artistId,
    String? startAfterCursor,
    GetOptions? options,
  });

  Future<void> createBooking({
    required String bookingId,
    required Booking booking,
  });

  Future<void> updateBookingStatus({
    required String bookingId,
    required BookingStatus newStatus,
    required String actorUid,
    int? offeredPrice,
    String? declineReason,
  });

  Future<List<Booking>> getPendingBookingsForArtistAndDate({
    required String artistId,
    required String date,
  });

  Future<void> acceptBookingBatch({
    required String bookingId,
    required String artistId,
    required String date,
    required String actorUid,
  });

  OptimisticWriteResult<Booking> createBookingOptimistic({
    required Booking booking,
    void Function(Booking)? onSuccess,
    void Function(Exception)? onError,
  });
}
