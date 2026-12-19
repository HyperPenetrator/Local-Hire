import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dhulia/features/admin/domain/admin_repository.dart';
import 'package:dhulia/features/admin/domain/report_model.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/artists/domain/artist_repository.dart';

class FirestoreAdminRepository implements AdminRepository {
  FirestoreAdminRepository({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _artistRef(String artistId) {
    return _firestore.collection('artists').doc(artistId);
  }

  Query<Map<String, dynamic>> _artistQuery({
    required bool hidden,
    bool? verified,
  }) {
    var query = _firestore
        .collection('artists')
        .where('hidden', isEqualTo: hidden)
        .orderBy('name');
    if (verified != null) {
      query = query.where('verified', isEqualTo: verified);
    }
    return query;
  }

  bool _isCompleteProfile(Artist artist) {
    return artist.name.trim().isNotEmpty &&
        artist.categories.isNotEmpty &&
        artist.districts.isNotEmpty &&
        artist.priceFrom > 0 &&
        artist.photosCount > 0;
  }

  Future<ArtistPage> _artistPage(
    Query<Map<String, dynamic>> query,
    int limit,
    String? startAfter,
  ) async {
    var pageQuery = query.limit(limit);
    if (startAfter != null && startAfter.isNotEmpty) {
      pageQuery = pageQuery.startAfter([startAfter]);
    }
    final snapshot = await pageQuery.get();
    final artists = snapshot.docs
        .map((doc) => Artist.fromMap(doc.id, doc.data()))
        .toList();
    return ArtistPage(
      artists: artists,
      lastCursor: snapshot.docs.isNotEmpty
          ? snapshot.docs.last.data()['name'] as String
          : null,
      hasMore: snapshot.docs.length == limit,
    );
  }

  @override
  Future<bool> isAdmin(String uid) async {
    final snapshot = await _firestore.collection('admins').doc(uid).get();
    return snapshot.exists;
  }

  @override
  Future<ArtistPage> getPendingVerification({
    int limit = 20,
    String? startAfter,
  }) async {
    final page = await _artistPage(
      _artistQuery(hidden: false, verified: false),
      limit,
      startAfter,
    );
    final complete = page.artists.where(_isCompleteProfile).toList();
    return ArtistPage(
      artists: complete,
      lastCursor: page.lastCursor,
      hasMore: page.hasMore,
    );
  }

  @override
  Future<ArtistPage> getHiddenArtists({
    int limit = 20,
    String? startAfter,
  }) {
    return _artistPage(
      _artistQuery(hidden: true),
      limit,
      startAfter,
    );
  }

  @override
  Future<AdminReportPage> getReports({
    int limit = 20,
    DateTime? startAfter,
  }) async {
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
      final artistSnapshot =
          await _artistRef(report.artistId).get();
      final artistName = artistSnapshot.exists
          ? (artistSnapshot.data()?['name'] as String? ?? report.artistId)
          : report.artistId;
      return AdminReport(report: report, artistName: artistName);
    }));
    return AdminReportPage(
      reports: reports,
      lastCursor: reports.isEmpty ? null : reports.last.report.createdAt,
      hasMore: snapshot.docs.length == limit,
    );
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