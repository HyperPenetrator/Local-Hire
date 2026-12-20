import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dhulia/features/admin/domain/admin_repository.dart';
import 'package:dhulia/features/admin/domain/report_model.dart';

// ignore_for_file: prefer_initializing_formals

class FirestoreReportRepository implements ReportRepository {
  FirestoreReportRepository({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  @override
  Future<void> createReport({
    required String reportId,
    required String artistId,
    required String reporterId,
    required ReportReason reason,
    required String note,
  }) async {
    await _firestore.collection('reports').doc(reportId).set(Report(
      id: reportId,
      artistId: artistId,
      reporterId: reporterId,
      reason: reason,
      note: note,
      createdAt: DateTime.now(),
    ).toMap());
  }
}