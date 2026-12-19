import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dhulia/features/admin/data/firestore_admin_repository.dart';
import 'package:dhulia/features/admin/data/firestore_report_repository.dart';
import 'package:dhulia/features/admin/domain/admin_repository.dart';
import 'package:dhulia/features/auth/presentation/auth_controller.dart';

/// Creates a report. Customers use this; only admins can read reports.
final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return FirestoreReportRepository(firestore: FirebaseFirestore.instance);
});

/// Reads admin data and applies verified/hidden changes. Admins only.
final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return FirestoreAdminRepository(firestore: FirebaseFirestore.instance);
});

final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(authControllerProvider).user?.uid;
});

final adminStatusProvider = FutureProvider.family<bool, String>((ref, uid) async {
  final repository = ref.watch(adminRepositoryProvider);
  return repository.isAdmin(uid);
});

final isAdminProvider = Provider<bool>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return false;
  return ref.watch(adminStatusProvider(uid)).valueOrNull ?? false;
});