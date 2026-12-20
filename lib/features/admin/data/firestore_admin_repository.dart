import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dhulia/features/admin/domain/admin_repository.dart';
import 'package:dhulia/features/admin/domain/report_model.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/artists/domain/artist_repository.dart';

// ignore_for_file: prefer_initializing_formals

class FirestoreAdminRepository implements AdminRepository {
  FirestoreAdminRepository({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _artistRef(String artistId) {
    return _firestore.collection('artists').doc(artistId);
  }

  bool _isCompleteProfile(Artist artist) {
    return artist.name.trim().isNotEmpty &&
        artist.categories.isNotEmpty &&
        artist.districts.isNotEmpty &&
        artist.priceFrom > 0 &&
        artist.photosCount > 0;
  }

  @override
  Future<bool> isAdmin(String uid) async {
    try {
      final snapshot = await _firestore.collection('admins').doc(uid).get();
      return snapshot.exists;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<ArtistPage> getPendingVerification({
    int limit = 20,
    String? startAfter,
  }) async {
    try {
      var query = _firestore
          .collection('artists')
          .where('hidden', isEqualTo: false)
          .orderBy('name');
      if (startAfter != null && startAfter.isNotEmpty) {
        query = query.startAfter([startAfter]);
      }
      final snapshot = await query.limit(limit).get();
      final allArtists = snapshot.docs
          .map((doc) => Artist.fromMap(doc.id, doc.data()))
          .toList();
      final pendingComplete = allArtists
          .where((artist) => !artist.verified && _isCompleteProfile(artist))
          .toList();

      return ArtistPage(
        artists: pendingComplete,
        lastCursor: snapshot.docs.isNotEmpty
            ? snapshot.docs.last.data()['name'] as String?
            : null,
        hasMore: snapshot.docs.length == limit,
      );
    } catch (_) {
      return const ArtistPage(artists: [], lastCursor: null, hasMore: false);
    }
  }

  @override
  Future<ArtistPage> getHiddenArtists({
    int limit = 20,
    String? startAfter,
  }) async {
    try {
      var query = _firestore
          .collection('artists')
          .where('hidden', isEqualTo: true);
      if (startAfter != null && startAfter.isNotEmpty) {
        query = query.startAfter([startAfter]);
      }
      final snapshot = await query.limit(limit).get();
      final artists = snapshot.docs
          .map((doc) => Artist.fromMap(doc.id, doc.data()))
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));

      return ArtistPage(
        artists: artists,
        lastCursor: snapshot.docs.isNotEmpty
            ? snapshot.docs.last.id
            : null,
        hasMore: snapshot.docs.length == limit,
      );
    } catch (_) {
      return const ArtistPage(artists: [], lastCursor: null, hasMore: false);
    }
  }

  @override
  Future<AdminReportPage> getReports({
    int limit = 20,
    DateTime? startAfter,
  }) async {
    try {
      var query = _firestore
          .collection('reports')
          .orderBy('createdAt', descending: true)
          .limit(limit);
      if (startAfter != null) {
        query = query.startAfter([Timestamp.fromDate(startAfter)]);
      }
      final snapshot = await query.get();
      final reports = await Future.wait(snapshot.docs.map((doc) async {
        final report = Report.fromMap(doc.id, doc.data());
        try {
          final artistSnapshot = await _artistRef(report.artistId).get();
          final artistName = artistSnapshot.exists
              ? (artistSnapshot.data()?['name'] as String? ?? report.artistId)
              : report.artistId;
          return AdminReport(report: report, artistName: artistName);
        } catch (_) {
          return AdminReport(report: report, artistName: report.artistId);
        }
      }));
      return AdminReportPage(
        reports: reports,
        lastCursor: reports.isEmpty ? null : reports.last.report.createdAt,
        hasMore: snapshot.docs.length == limit,
      );
    } catch (_) {
      return const AdminReportPage(reports: [], lastCursor: null, hasMore: false);
    }
  }

  @override
  Future<void> setVerified(String artistId, bool verified) async {
    await _artistRef(artistId).update({'verified': verified});
  }

  @override
  Future<void> setHidden(String artistId, bool hidden) async {
    await _artistRef(artistId).update({'hidden': hidden});
  }
}
