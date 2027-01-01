import 'package:cloud_firestore/cloud_firestore.dart';

enum BookingStatus {
  pending,
  accepted,
  declined,
  counterOffered,
  completed,
  cancelled,
}

extension BookingStatusExtension on BookingStatus {
  String get value {
    switch (this) {
      case BookingStatus.pending:
        return 'pending';
      case BookingStatus.accepted:
        return 'accepted';
      case BookingStatus.declined:
        return 'declined';
      case BookingStatus.counterOffered:
        return 'counter_offered';
      case BookingStatus.completed:
        return 'completed';
      case BookingStatus.cancelled:
        return 'cancelled';
    }
  }
}

BookingStatus bookingStatusFromString(String value) {
  switch (value) {
    case 'pending':
      return BookingStatus.pending;
    case 'accepted':
      return BookingStatus.accepted;
    case 'declined':
      return BookingStatus.declined;
    case 'counter_offered':
      return BookingStatus.counterOffered;
    case 'completed':
      return BookingStatus.completed;
    case 'cancelled':
      return BookingStatus.cancelled;
    default:
      throw ArgumentError('Invalid booking status: $value');
  }
}

class Booking {
  const Booking({
    required this.id,
    required this.customerId,
    required this.artistId,
    required this.date,
    required this.eventType,
    required this.district,
    required this.locationText,
    required this.customerPhone,
    required this.audienceSize,
    required this.note,
    required this.status,
    this.offeredPrice,
    required this.createdAt,
    required this.updatedAt,
    this.declineReason,
    this.customerName,
    this.artistName,
  });

  final String id;
  final String customerId;
  final String artistId;
  final String date;
  final String eventType;
  final String district;
  final String locationText;
  final String customerPhone;
  final int audienceSize;
  final String note;
  final BookingStatus status;
  final int? offeredPrice;
  final Timestamp createdAt;
  final Timestamp updatedAt;
  final String? declineReason;
  final String? customerName;
  final String? artistName;

  factory Booking.fromMap(String id, Map<String, dynamic> map) {
    return Booking(
      id: id,
      customerId: map['customerId'] as String? ?? '',
      artistId: map['artistId'] as String? ?? '',
      date: map['date'] as String? ?? '',
      eventType: map['eventType'] as String? ?? '',
      district: map['district'] as String? ?? '',
      locationText: map['locationText'] as String? ?? '',
      customerPhone: map['customerPhone'] as String? ?? '',
      audienceSize: (map['audienceSize'] as num?)?.toInt() ?? 0,
      note: map['note'] as String? ?? '',
      status: bookingStatusFromString(map['status'] as String? ?? 'pending'),
      offeredPrice: (map['offeredPrice'] as num?)?.toInt(),
      createdAt: map['createdAt'] as Timestamp? ?? Timestamp.now(),
      updatedAt: map['updatedAt'] as Timestamp? ?? Timestamp.now(),
      declineReason: map['declineReason'] as String?,
      customerName: map['customerName'] as String?,
      artistName: map['artistName'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId,
      'artistId': artistId,
      'date': date,
      'eventType': eventType,
      'district': district,
      'locationText': locationText,
      'customerPhone': customerPhone,
      'audienceSize': audienceSize,
      'note': note,
      'status': status.value,
      'offeredPrice': offeredPrice,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'declineReason': declineReason,
      if (customerName != null) 'customerName': customerName,
      if (artistName != null) 'artistName': artistName,
    };
  }

  Booking copyWith({
    String? customerId,
    String? artistId,
    String? date,
    String? eventType,
    String? district,
    String? locationText,
    String? customerPhone,
    int? audienceSize,
    String? note,
    BookingStatus? status,
    int? offeredPrice,
    Timestamp? createdAt,
    Timestamp? updatedAt,
    String? declineReason,
    String? customerName,
    String? artistName,
  }) {
    return Booking(
      id: id,
      customerId: customerId ?? this.customerId,
      artistId: artistId ?? this.artistId,
      date: date ?? this.date,
      eventType: eventType ?? this.eventType,
      district: district ?? this.district,
      locationText: locationText ?? this.locationText,
      customerPhone: customerPhone ?? this.customerPhone,
      audienceSize: audienceSize ?? this.audienceSize,
      note: note ?? this.note,
      status: status ?? this.status,
      offeredPrice: offeredPrice ?? this.offeredPrice,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      declineReason: declineReason ?? this.declineReason,
      customerName: customerName ?? this.customerName,
      artistName: artistName ?? this.artistName,
    );
  }
}

class BookingStatusValidator {
  static const Map<BookingStatus, Set<BookingStatus>> _validTransitions = {
    BookingStatus.pending: {
      BookingStatus.accepted,
      BookingStatus.declined,
      BookingStatus.counterOffered,
      BookingStatus.cancelled,
    },
    BookingStatus.accepted: {
      BookingStatus.completed,
      BookingStatus.cancelled,
    },
    BookingStatus.counterOffered: {
      BookingStatus.accepted,
      BookingStatus.declined,
      BookingStatus.cancelled,
    },
    BookingStatus.declined: {},
    BookingStatus.completed: {},
    BookingStatus.cancelled: {},
  };

  static bool isValidTransition(BookingStatus from, BookingStatus to) {
    if (from == to) return true;
    return _validTransitions[from]?.contains(to) ?? false;
  }

  static Set<BookingStatus> validNextStatuses(BookingStatus from) {
    return _validTransitions[from] ?? {};
  }

  static bool canCustomerAct(BookingStatus currentStatus, BookingStatus newStatus) {
    switch (currentStatus) {
      case BookingStatus.pending:
        return newStatus == BookingStatus.cancelled;
      case BookingStatus.accepted:
        return newStatus == BookingStatus.completed || newStatus == BookingStatus.cancelled;
      case BookingStatus.counterOffered:
        return newStatus == BookingStatus.accepted ||
            newStatus == BookingStatus.declined ||
            newStatus == BookingStatus.cancelled;
      default:
        return false;
    }
  }

  static bool canArtistAct(BookingStatus currentStatus, BookingStatus newStatus) {
    switch (currentStatus) {
      case BookingStatus.pending:
        return newStatus == BookingStatus.accepted ||
            newStatus == BookingStatus.declined ||
            newStatus == BookingStatus.counterOffered;
      case BookingStatus.accepted:
        return newStatus == BookingStatus.completed || newStatus == BookingStatus.cancelled;
      case BookingStatus.counterOffered:
        return newStatus == BookingStatus.accepted ||
            newStatus == BookingStatus.declined ||
            newStatus == BookingStatus.cancelled;
      default:
        return false;
    }
  }

  static String? getDeclineReason(BookingStatus from, BookingStatus to) {
    if (from == BookingStatus.pending && to == BookingStatus.declined) {
      return 'declined';
    }
    if (from == BookingStatus.counterOffered && to == BookingStatus.declined) {
      return 'declined';
    }
    return null;
  }
}

class BookingValidatorException implements Exception {
  const BookingValidatorException(this.message);

  final String message;

  @override
  String toString() => 'BookingValidatorException: $message';
}

bool isDatePast(String isoDate) {
  final now = DateTime.now();
  final eventDate = DateTime.tryParse(isoDate);
  if (eventDate == null) return false;
  final today = DateTime(now.year, now.month, now.day);
  final eventDay = DateTime(eventDate.year, eventDate.month, eventDate.day);
  return eventDay.isBefore(today);
}
