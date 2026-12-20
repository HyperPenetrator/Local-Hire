import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:dhulia/core/routing/app_router.dart';
import 'package:dhulia/core/utils/formatters.dart';
import 'package:dhulia/core/widgets.dart';
import 'package:dhulia/features/admin/domain/report_model.dart';
import 'package:dhulia/features/admin/presentation/admin_providers.dart';
import 'package:dhulia/features/admin/presentation/report_reason_label.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/l10n/app_localizations.dart';

class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final uid = ref.watch(currentUserIdProvider);

    Widget buildBody() {
      if (uid == null) {
        return _AdminMessage(
          icon: Icons.lock_outline,
          title: l10n.adminNotAuthorized,
        );
      }
      final status = ref.watch(adminStatusProvider(uid));
      return status.when(
        loading: () => _AdminMessage(
          icon: Icons.sync,
          title: l10n.adminLoading,
        ),
        error: (error, _) => _AdminMessage(
          icon: Icons.error_outline,
          title: l10n.adminError,
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(adminStatusProvider(uid)),
        ),
        data: (isAdmin) => isAdmin
            ? const _AdminDashboard()
            : _AdminMessage(
                icon: Icons.lock_outline,
                title: l10n.adminNotAuthorized,
              ),
      );
    }

    final body = buildBody();
    if (body is _AdminDashboard) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.settings);
            }
          },
        ),
        title: Text(l10n.adminTitle),
      ),
      body: body,
    );
  }
}

class _AdminDashboard extends ConsumerWidget {
  const _AdminDashboard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.settings);
              }
            },
          ),
          title: Text(l10n.adminTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.adminTabPending),
              Tab(text: l10n.adminTabReports),
              Tab(text: l10n.adminTabHidden),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _PendingVerificationTab(),
            _ReportsTab(),
            _HiddenArtistsTab(),
          ],
        ),
      ),
    );
  }
}

class _PendingVerificationTab extends ConsumerStatefulWidget {
  const _PendingVerificationTab();

  @override
  ConsumerState<_PendingVerificationTab> createState() =>
      _PendingVerificationTabState();
}

class _PendingVerificationTabState
    extends ConsumerState<_PendingVerificationTab> {
  List<Artist> _artists = const <Artist>[];
  bool _loading = true;
  bool _acting = false;
  bool _failed = false;
  String? _cursor;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool more = false}) async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await ref
          .read(adminRepositoryProvider)
          .getPendingVerification(limit: 20, startAfter: more ? _cursor : null);
      if (!mounted) return;
      setState(() {
        _artists = more ? [..._artists, ...page.artists] : page.artists;
        _cursor = page.lastCursor;
        _hasMore = page.hasMore;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _removeAndAct(
    Artist artist,
    Future<void> Function() write,
  ) {
    if (_acting) return;
    final index = _artists.indexWhere((item) => item.id == artist.id);
    if (index < 0) return;
    setState(() {
      _artists.removeAt(index);
      _acting = true;
    });
    unawaited(write().then(
      (_) {
        if (!mounted) return;
        setState(() => _acting = false);
        _showSuccess();
      },
      onError: (Object _) {
        if (!mounted) return;
        setState(() {
          _acting = false;
          _artists.insert(index.clamp(0, _artists.length), artist);
        });
        _showError();
      },
    ));
  }

  void _showSuccess() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).adminActionSuccess)),
    );
  }

  void _showError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).adminActionFailed),
      ),
    );
  }

  void _verify(Artist artist) {
    _removeAndAct(
      artist,
      () => ref.read(adminRepositoryProvider).setVerified(artist.id, true),
    );
  }

  void _hide(Artist artist) {
    _removeAndAct(
      artist,
      () => ref.read(adminRepositoryProvider).setHidden(artist.id, true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading && _artists.isEmpty) {
      return _AdminMessage(icon: Icons.sync, title: l10n.adminLoading);
    }
    if (_failed && _artists.isEmpty) {
      return _AdminMessage(
        icon: Icons.error_outline,
        title: l10n.adminError,
        actionLabel: l10n.retry,
        onAction: () => _load(),
      );
    }
    if (_artists.isEmpty) {
      return _AdminMessage(icon: Icons.people_outline, title: l10n.adminNoPending);
    }
    return Column(
      children: [
        if (_loading) const LinearProgressIndicator(),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(14),
            itemCount: _artists.length + (_hasMore ? 1 : 0),
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              if (index == _artists.length) {
                return _LoadMore(
                  loading: _loading,
                  hasMore: _hasMore,
                  onLoad: () => _load(more: true),
                );
              }
              final artist = _artists[index];
              return _ArtistAdminCard(
                artist: artist,
                actions: [
                  SmallPrimaryButton(
                    onPressed: _acting ? null : () => _verify(artist),
                    child: Text(l10n.adminVerify),
                  ),
                  SmallQuietButton(
                    onPressed: _acting ? null : () => _hide(artist),
                    child: Text(l10n.adminHide),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HiddenArtistsTab extends ConsumerStatefulWidget {
  const _HiddenArtistsTab();

  @override
  ConsumerState<_HiddenArtistsTab> createState() => _HiddenArtistsTabState();
}

class _HiddenArtistsTabState extends ConsumerState<_HiddenArtistsTab> {
  List<Artist> _artists = const <Artist>[];
  bool _loading = true;
  bool _acting = false;
  bool _failed = false;
  String? _cursor;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool more = false}) async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await ref
          .read(adminRepositoryProvider)
          .getHiddenArtists(limit: 20, startAfter: more ? _cursor : null);
      if (!mounted) return;
      setState(() {
        _artists = more ? [..._artists, ...page.artists] : page.artists;
        _cursor = page.lastCursor;
        _hasMore = page.hasMore;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _removeAndAct(
    Artist artist,
    Future<void> Function() write,
  ) {
    if (_acting) return;
    final index = _artists.indexWhere((item) => item.id == artist.id);
    if (index < 0) return;
    setState(() {
      _artists.removeAt(index);
      _acting = true;
    });
    unawaited(write().then(
      (_) {
        if (!mounted) return;
        setState(() => _acting = false);
        _showSuccess();
      },
      onError: (Object _) {
        if (!mounted) return;
        setState(() {
          _acting = false;
          _artists.insert(index.clamp(0, _artists.length), artist);
        });
        _showError();
      },
    ));
  }

  void _updateFlag(Artist artist, Artist updated, Future<void> Function() write) {
    if (_acting) return;
    final index = _artists.indexWhere((item) => item.id == artist.id);
    if (index < 0) return;
    setState(() {
      _artists[index] = updated;
      _acting = true;
    });
    unawaited(write().then(
      (_) {
        if (!mounted) return;
        setState(() => _acting = false);
        _showSuccess();
      },
      onError: (Object _) {
        if (!mounted) return;
        setState(() {
          _acting = false;
          _artists[index] = artist;
        });
        _showError();
      },
    ));
  }

  void _showSuccess() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).adminActionSuccess)),
    );
  }

  void _showError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).adminActionFailed),
      ),
    );
  }

  void _unhide(Artist artist) {
    _removeAndAct(
      artist,
      () => ref.read(adminRepositoryProvider).setHidden(artist.id, false),
    );
  }

  void _toggleVerified(Artist artist) {
    _updateFlag(
      artist,
      artist.copyWith(verified: !artist.verified),
      () => ref
          .read(adminRepositoryProvider)
          .setVerified(artist.id, !artist.verified),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading && _artists.isEmpty) {
      return _AdminMessage(icon: Icons.sync, title: l10n.adminLoading);
    }
    if (_failed && _artists.isEmpty) {
      return _AdminMessage(
        icon: Icons.error_outline,
        title: l10n.adminError,
        actionLabel: l10n.retry,
        onAction: () => _load(),
      );
    }
    if (_artists.isEmpty) {
      return _AdminMessage(icon: Icons.block, title: l10n.adminNoHidden);
    }
    return Column(
      children: [
        if (_loading) const LinearProgressIndicator(),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(14),
            itemCount: _artists.length + (_hasMore ? 1 : 0),
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              if (index == _artists.length) {
                return _LoadMore(
                  loading: _loading,
                  hasMore: _hasMore,
                  onLoad: () => _load(more: true),
                );
              }
              final artist = _artists[index];
              return _ArtistAdminCard(
                artist: artist,
                actions: [
                  SmallSecondaryButton(
                    onPressed: _acting ? null : () => _unhide(artist),
                    child: Text(l10n.adminUnhide),
                  ),
                  SmallQuietButton(
                    onPressed: _acting ? null : () => _toggleVerified(artist),
                    child: Text(artist.verified ? l10n.adminUnverify : l10n.adminVerify),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ReportsTab extends ConsumerStatefulWidget {
  const _ReportsTab();

  @override
  ConsumerState<_ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends ConsumerState<_ReportsTab> {
  List<AdminReport> _reports = const <AdminReport>[];
  bool _loading = true;
  bool _failed = false;
  DateTime? _cursor;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool more = false}) async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await ref
          .read(adminRepositoryProvider)
          .getReports(limit: 20, startAfter: more ? _cursor : null);
      if (!mounted) return;
      setState(() {
        _reports = more ? [..._reports, ...page.reports] : page.reports;
        _cursor = page.lastCursor;
        _hasMore = page.hasMore;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading && _reports.isEmpty) {
      return _AdminMessage(icon: Icons.sync, title: l10n.adminLoading);
    }
    if (_failed && _reports.isEmpty) {
      return _AdminMessage(
        icon: Icons.error_outline,
        title: l10n.adminError,
        actionLabel: l10n.retry,
        onAction: () => _load(),
      );
    }
    if (_reports.isEmpty) {
      return _AdminMessage(icon: Icons.flag_outlined, title: l10n.adminNoReports);
    }
    return Column(
      children: [
        if (_loading) const LinearProgressIndicator(),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(14),
            itemCount: _reports.length + (_hasMore ? 1 : 0),
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              if (index == _reports.length) {
                return _LoadMore(
                  loading: _loading,
                  hasMore: _hasMore,
                  onLoad: () => _load(more: true),
                );
              }
              final entry = _reports[index];
              return _ReportCard(
                entry: entry,
                onViewArtist: () =>
                    GoRouter.of(context).push('/artist/${entry.report.artistId}'),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ArtistAdminCard extends StatelessWidget {
  const _ArtistAdminCard({
    required this.artist,
    required this.actions,
  });

  final Artist artist;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final details = <String>[
      if (artist.categories.isNotEmpty)
        formatCategory(artist.categories.first, l10n),
      if (artist.districts.isNotEmpty) formatDistrict(artist.districts.first),
    ].join(' · ');

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.sand,
                child: Text(
                  artist.name.isEmpty ? '?' : artist.name.substring(0, 1).toUpperCase(),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  artist.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (artist.verified) const VerifiedBadge(size: 15),
            ],
          ),
          if (details.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              details,
              style: theme.textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  artist.hidden ? l10n.adminHidden : l10n.adminPending,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.muted,
                  ),
                ),
              ),
              ...actions,
            ],
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.entry,
    required this.onViewArtist,
  });

  final AdminReport entry;
  final VoidCallback onViewArtist;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final report = entry.report;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  entry.artistName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                DateFormat('dd MMM yyyy', l10n.localeName).format(report.createdAt),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.flag_outlined, size: 16, color: AppColors.red),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  reportReasonLabel(report.reason, l10n),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          if (report.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              l10n.adminNote,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.muted,
              ),
            ),
            Text(
              report.note,
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: SmallQuietButton(
              onPressed: onViewArtist,
              child: Text(l10n.adminViewArtist),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadMore extends StatelessWidget {
  const _LoadMore({
    required this.loading,
    required this.hasMore,
    required this.onLoad,
  });

  final bool loading;
  final bool hasMore;
  final VoidCallback onLoad;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (!hasMore) return const SizedBox(height: 16);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: SmallPrimaryButton(
          onPressed: onLoad,
          child: Text(l10n.adminLoadMore),
        ),
      ),
    );
  }
}

class _AdminMessage extends StatelessWidget {
  const _AdminMessage({
    required this.icon,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.muted,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 12),
              SmallPrimaryButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}