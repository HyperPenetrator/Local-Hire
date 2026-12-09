import 'dart:typed_data';

class Artist {
  const Artist({
    required this.id,
    required this.name,
    required this.nameLower,
    required this.categories,
    required this.groupSize,
    required this.districts,
    required this.priceFrom,
    required this.priceNote,
    required this.languages,
    required this.bio,
    this.coverThumb,
    required this.videoLinks,
    required this.phone,
    required this.whatsapp,
    required this.unavailableDates,
    required this.verified,
    required this.ratingSum,
    required this.ratingCount,
    required this.hidden,
    this.photosCount = 0,
  });

  final String id;
  final String name;
  final String nameLower;
  final List<String> categories;
  final String groupSize;
  final List<String> districts;
  final int priceFrom;
  final String priceNote;
  final List<String> languages;
  final String bio;
  final Uint8List? coverThumb;
  final List<String> videoLinks;
  final String phone;
  final String whatsapp;
  final List<String> unavailableDates;
  final bool verified;
  final int ratingSum;
  final int ratingCount;
  final bool hidden;
  final int photosCount;

  double get averageRating => ratingCount > 0 ? ratingSum / ratingCount : 0.0;

  factory Artist.fromMap(String id, Map<String, dynamic> map) {
    return Artist(
      id: id,
      name: map['name'] as String? ?? '',
      nameLower: map['nameLower'] as String? ?? '',
      categories: (map['categories'] as List<dynamic>? ?? []).cast<String>(),
      groupSize: map['groupSize'] as String? ?? '',
      districts: (map['districts'] as List<dynamic>? ?? []).cast<String>(),
      priceFrom: (map['priceFrom'] as num?)?.toInt() ?? 0,
      priceNote: map['priceNote'] as String? ?? '',
      languages: (map['languages'] as List<dynamic>? ?? []).cast<String>(),
      bio: map['bio'] as String? ?? '',
      coverThumb: map['coverThumb'] != null
          ? (map['coverThumb'] as List).cast<int>().toUint8List()
          : null,
      videoLinks: (map['videoLinks'] as List<dynamic>? ?? []).cast<String>(),
      phone: map['phone'] as String? ?? '',
      whatsapp: map['whatsapp'] as String? ?? '',
      unavailableDates:
          (map['unavailableDates'] as List<dynamic>? ?? []).cast<String>(),
      verified: map['verified'] as bool? ?? false,
      ratingSum: (map['ratingSum'] as num?)?.toInt() ?? 0,
      ratingCount: (map['ratingCount'] as num?)?.toInt() ?? 0,
      hidden: map['hidden'] as bool? ?? false,
      photosCount: (map['photosCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'nameLower': nameLower,
      'categories': categories,
      'groupSize': groupSize,
      'districts': districts,
      'priceFrom': priceFrom,
      'priceNote': priceNote,
      'languages': languages,
      'bio': bio,
      'coverThumb': coverThumb,
      'videoLinks': videoLinks,
      'phone': phone,
      'whatsapp': whatsapp,
      'unavailableDates': unavailableDates,
      'verified': verified,
      'ratingSum': ratingSum,
      'ratingCount': ratingCount,
      'hidden': hidden,
      'photosCount': photosCount,
    };
  }

  Artist copyWith({
    String? name,
    String? nameLower,
    List<String>? categories,
    String? groupSize,
    List<String>? districts,
    int? priceFrom,
    String? priceNote,
    List<String>? languages,
    String? bio,
    Uint8List? coverThumb,
    List<String>? videoLinks,
    String? phone,
    String? whatsapp,
    List<String>? unavailableDates,
    bool? verified,
    int? ratingSum,
    int? ratingCount,
    bool? hidden,
    int? photosCount,
  }) {
    return Artist(
      id: id,
      name: name ?? this.name,
      nameLower: nameLower ?? this.nameLower,
      categories: categories ?? this.categories,
      groupSize: groupSize ?? this.groupSize,
      districts: districts ?? this.districts,
      priceFrom: priceFrom ?? this.priceFrom,
      priceNote: priceNote ?? this.priceNote,
      languages: languages ?? this.languages,
      bio: bio ?? this.bio,
      coverThumb: coverThumb ?? this.coverThumb,
      videoLinks: videoLinks ?? this.videoLinks,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      unavailableDates: unavailableDates ?? this.unavailableDates,
      verified: verified ?? this.verified,
      ratingSum: ratingSum ?? this.ratingSum,
      ratingCount: ratingCount ?? this.ratingCount,
      hidden: hidden ?? this.hidden,
      photosCount: photosCount ?? this.photosCount,
    );
  }
}

extension Uint8ListExtension on List<int> {
  Uint8List toUint8List() => Uint8List.fromList(this);
}
