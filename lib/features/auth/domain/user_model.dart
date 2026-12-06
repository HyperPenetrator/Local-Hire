import 'package:cloud_firestore/cloud_firestore.dart';

/// The role a user chooses during onboarding. A user can hold one role at a time.
enum UserRole {
  customer,
  artist;

  /// Parses the stored string value, returning `null` for anything unknown.
  static UserRole? fromValue(String? value) {
    return switch (value) {
      'customer' => UserRole.customer,
      'artist' => UserRole.artist,
      _ => null,
    };
  }
}

extension UserRoleExtension on UserRole {
  String get value => switch (this) {
        UserRole.customer => 'customer',
        UserRole.artist => 'artist',
      };
}

/// A user's profile document stored in `users/{uid}`.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.phone,
    required this.role,
    required this.language,
    required this.createdAt,
    this.fcmToken,
  });

  final String uid;
  final String name;
  final String phone;
  final UserRole? role;
  final String language;
  final DateTime createdAt;
  final String? fcmToken;

  bool get hasRole => role != null;

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      name: map['name'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      role: UserRole.fromValue(map['role'] as String?),
      language: map['language'] as String? ?? 'en',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      fcmToken: map['fcmToken'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'role': role?.value,
      'language': language,
      'createdAt': createdAt,
      'fcmToken': fcmToken,
    };
  }

  AppUser copyWith({
    String? name,
    String? phone,
    UserRole? role,
    String? language,
    String? fcmToken,
  }) {
    return AppUser(
      uid: uid,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      language: language ?? this.language,
      createdAt: createdAt,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }
}
