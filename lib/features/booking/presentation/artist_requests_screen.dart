import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dhulia/core/sync/sync_state.dart';
import 'package:dhulia/core/utils/formatters.dart';
import 'package:dhulia/core/widgets.dart';
import 'package:dhulia/features/booking/domain/booking_model.dart';
import 'package:dhulia/features/auth/presentation/auth_controller.dart';
import 'package:dhulia/l10n/app_localizations.dart';
import 'package:dhulia/main.dart' as app_main;

class ArtistRequestsScreen extends ConsumerStatefulWidget {
  const ArtistRequestsScreen({super.key});

  @override
  ConsumerState<ArtistRequestsScreen> createState() =>
      _ArtistRequestsScreenState();
}

class _ArtistRequestsScreenState extends ConsumerState<ArtistRequestsScreen> {
  String? _lastCursor;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  final List<Booking> _bookings = [];
  final Set<String> _processingIds = {};
  int _selectedTab = 0; // 0 = New, 1 = Accepted, 2 = Past

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings({bool loadMore = false}) async {
    if (_isLoadingMore) return;
    if (loadMore && (!_hasMore || _lastCursor == null)) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final artistId = ref.read(authControllerProvider).user?.uid ?? '';

      if (artistId.isEmpty) return;

      final repository = ref.read(app_main.bookingRepositoryProvider);
      final page = await repository.getArtistBookings(
        artistId: artistId,
        startAfterCursor: loadMore ? _lastCursor : null,
        options: const GetOptions(source: Source.cache),
      );

      if (mounted) {
        setState(() {
          if (loadMore) {
            _bookings.addAll(page.bookings);
          } else {
            _bookings.clear();
            _bookings.addAll(page.bookings);
          }
          _lastCursor = page.lastCursor;
          _hasMore = page.hasMore;
        });
      }
    } catch (_) {
      // Error handled by UI
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
        });
      }
    }
  }

  Future<void> _acceptBooking(Booking booking) async {
    _setProcessing(booking.id, true);
    try {
      final repository = ref.read(app_main.bookingRepositoryProvider);
      await repository.acceptBookingBatch(
        bookingId: booking.id,
        artistId: booking.artistId,
        date: booking.date,
        actorUid: booking.artistId,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).artistRequestsAcceptSuccess,
            ),
          ),
        );
        _loadBookings();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).bookingActionFailed),
          ),
        );
      }
    } finally {
      _setProcessing(booking.id, false);
    }
  }

  Future<void> _declineBooking(Booking booking) async {
    _setProcessing(booking.id, true);
    try {
      final repository = ref.read(app_main.bookingRepositoryProvider);
      await repository.updateBookingStatus(
        bookingId: booking.id,
        newStatus: BookingStatus.declined,
        actorUid: booking.artistId,
        declineReason: 'declined',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).artistRequestsDeclineSuccess,
            ),
          ),
        );
        _loadBookings();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).bookingActionFailed),
          ),
        );
      }
    } finally {
      _setProcessing(booking.id, false);
    }
  }

  Future<void> _counterOffer(Booking booking) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();

    final price = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.artistRequestsCounter),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: l10n.artistRequestsCounterLabel,
            hintText: l10n.artistRequestsCounterHint,
          ),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.retry),
          ),
          FilledButton(
            onPressed: () {
              final value = int.tryParse(controller.text.trim());
              Navigator.pop(dialogContext, value);
            },
            child: Text(l10n.artistRequestsCounterSubmit),
          ),
        ],
      ),
    );

    if (price == null) return;

    _setProcessing(booking.id, true);
    try {
      final repository = ref.read(app_main.bookingRepositoryProvider);
      await repository.updateBookingStatus(
        bookingId: booking.id,
        newStatus: BookingStatus.counterOffered,
        actorUid: booking.artistId,
        offeredPrice: price,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).artistRequestsCounterSuccess,
            ),
          ),
        );
        _loadBookings();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).bookingActionFailed),
          ),
        );
      }
    } finally {
      _setProcessing(booking.id, false);
    }
  }

  Future<void> _completeBooking(Booking booking) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.myBookingsCompleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.retry),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.myBookingsActionComplete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    _setProcessing(booking.id, true);
    try {
      final repository = ref.read(app_main.bookingRepositoryProvider);
      await repository.updateBookingStatus(
        bookingId: booking.id,
        newStatus: BookingStatus.completed,
        actorUid: booking.artistId,
      );
      if (mounted) {
        _loadBookings();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorUnknown)),
        );
      }
    } finally {
      _setProcessing(booking.id, false);
    }
  }

  void _setProcessing(String id, bool processing) {
    setState(() {
      if (processing) {
        _processingIds.add(id);
      } else {
        _processingIds.remove(id);
      }
    });
  }

  bool isDatePast(String dateStr) {
    try {
      final parts = dateStr.split('-');
      final date = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
      final today = DateTime.now();
      final todayMidnight = DateTime(today.year, today.month, today.day);
      return date.isBefore(todayMidnight);
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen for auth state changes and reload bookings when user becomes available
    ref.listen(authControllerProvider, (_, next) {
      if (next.user?.uid != null) {
        _loadBookings();
      }
    });

    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final pendingBookings = _bookings
        .where((b) => b.status == BookingStatus.pending)
        .toList();
    final otherBookings = _bookings
        .where((b) => b.status != BookingStatus.pending)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.bone,
      appBar: AppBar(
        title: Text(
          l10n.artistRequestsTitle,
          style: TextStyle(
            fontFamily: AppFonts.heading,
            fontSize: AppTextSizes.wordmark,
            color: AppColors.red,
          ),
        ),
      ),
      body: Column(
        children: [
          const GamosaBand(),
          _buildTabBar(l10n),
          Expanded(
            child: OfflineBanner(
              child: _buildContent(
                l10n,
                theme,
                pendingBookings,
                otherBookings,
              ),
            ),
          ),
          _buildBottomNav(),
        ],
      ),
    );
  }

  Widget _buildTabBar(AppLocalizations l10n) {
    final tabs = [
      {
        'label': 'New',
        'count': _bookings
            .where((b) => b.status == BookingStatus.pending)
            .length,
      },
      {'label': l10n.myBookingsStatusAccepted, 'count': 0},
      {'label': l10n.myBookingsStatusCompleted, 'count': 0},
    ];

    return Container(
      color: AppColors.paper,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              label: tabs[0]['label'] as String,
              count: tabs[0]['count'] as int,
              isSelected: _selectedTab == 0,
              onTap: () => setState(() => _selectedTab = 0),
            ),
          ),
          Expanded(
            child: _TabButton(
              label: tabs[1]['label'] as String,
              count: tabs[1]['count'] as int,
              isSelected: _selectedTab == 1,
              onTap: () => setState(() => _selectedTab = 1),
            ),
          ),
          Expanded(
            child: _TabButton(
              label: tabs[2]['label'] as String,
              count: tabs[2]['count'] as int,
              isSelected: _selectedTab == 2,
              onTap: () => setState(() => _selectedTab = 2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    AppLocalizations l10n,
    ThemeData theme,
    List<Booking> pendingBookings,
    List<Booking> otherBookings,
  ) {
    if (_selectedTab == 0) {
      return _buildPendingTab(l10n, theme, pendingBookings);
    } else if (_selectedTab == 1) {
      return _buildAcceptedTab(l10n, theme, otherBookings);
    } else {
      return _buildPastTab(l10n, theme, otherBookings);
    }
  }

  Widget _buildPendingTab(
    AppLocalizations l10n,
    ThemeData theme,
    List<Booking> pendingBookings,
  ) {
    if (pendingBookings.isEmpty && !_isLoadingMore) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 48, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(
              l10n.artistRequestsEmpty,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenSide,
        12,
        AppSpacing.screenSide,
        16,
      ),
      children: [
        ...pendingBookings.map(
          (booking) => _BookingRequestCard(
            booking: booking,
            isProcessing: _processingIds.contains(booking.id),
            onAccept: () => _acceptBooking(booking),
            onDecline: () => _declineBooking(booking),
            onCounter: () => _counterOffer(booking),
          ),
        ),
        if (_hasMore)
          Center(
            child: TextButton(
              onPressed: _isLoadingMore
                  ? null
                  : () => _loadBookings(loadMore: true),
              child: _isLoadingMore
                  ? const CircularProgressIndicator()
                  : Text(l10n.loadMore),
            ),
          ),
      ],
    );
  }

  Widget _buildAcceptedTab(
    AppLocalizations l10n,
    ThemeData theme,
    List<Booking> otherBookings,
  ) {
    final acceptedBookings = otherBookings
        .where((b) => b.status == BookingStatus.accepted)
        .toList();

    if (acceptedBookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 48, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(
              l10n.artistRequestsEmpty,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenSide,
        12,
        AppSpacing.screenSide,
        16,
      ),
      children: [
        ...acceptedBookings.map(
          (booking) => _BookingHistoryCard(
            booking: booking,
            isProcessing: _processingIds.contains(booking.id),
            onComplete: isDatePast(booking.date)
                ? () => _completeBooking(booking)
                : null,
          ),
        ),
        if (_hasMore)
          Center(
            child: TextButton(
              onPressed: _isLoadingMore
                  ? null
                  : () => _loadBookings(loadMore: true),
              child: _isLoadingMore
                  ? const CircularProgressIndicator()
                  : Text(l10n.loadMore),
            ),
          ),
      ],
    );
  }

  Widget _buildPastTab(
    AppLocalizations l10n,
    ThemeData theme,
    List<Booking> otherBookings,
  ) {
    final pastBookings = otherBookings
        .where((b) => b.status != BookingStatus.accepted)
        .toList();

    if (pastBookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 48, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(
              l10n.artistRequestsEmpty,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenSide,
        12,
        AppSpacing.screenSide,
        16,
      ),
      children: [
        ...pastBookings.map(
          (booking) => _BookingHistoryCard(
            booking: booking,
            isProcessing: _processingIds.contains(booking.id),
            onComplete: null,
          ),
        ),
        if (_hasMore)
          Center(
            child: TextButton(
              onPressed: _isLoadingMore
                  ? null
                  : () => _loadBookings(loadMore: true),
              child: _isLoadingMore
                  ? const CircularProgressIndicator()
                  : Text(l10n.loadMore),
            ),
          ),
      ],
    );
  }

  Widget _buildBottomNav() {
    return AppBottomNavigation(
      variant: BottomNavVariant.artist,
      currentIndex: 0,
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? AppColors.red : AppColors.line,
              width: isSelected ? 2.5 : 1,
            ),
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium!.copyWith(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? AppColors.red : AppColors.muted,
              ),
            ),
            if (count > 0)
              Container(
                margin: const EdgeInsets.only(top: 2),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.red : AppColors.muted,
                  borderRadius: AppRadii.badge,
                ),
                child: Text(
                  '$count',
                  style: theme.textTheme.labelSmall!.copyWith(
                    fontSize: AppTextSizes.tiny,
                    color: AppColors.paper,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CustomerNameText extends ConsumerWidget {
  const _CustomerNameText({
    required this.booking,
    required this.defaultLabel,
    required this.style,
  });

  final Booking booking;
  final String defaultLabel;
  final TextStyle style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (booking.customerName != null && booking.customerName!.trim().isNotEmpty) {
      return Text(
        booking.customerName!,
        style: style,
        overflow: TextOverflow.ellipsis,
      );
    }

    final userAsync = ref.watch(userProfileProvider(booking.customerId));
    final displayName = userAsync.when(
      data: (user) => (user?.name != null && user!.name.trim().isNotEmpty)
          ? user.name
          : defaultLabel,
      loading: () => defaultLabel,
      error: (_, __) => defaultLabel,
    );

    return Text(
      displayName,
      style: style,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _BookingRequestCard extends StatelessWidget {
  const _BookingRequestCard({
    required this.booking,
    required this.isProcessing,
    required this.onAccept,
    required this.onDecline,
    required this.onCounter,
  });

  final Booking booking;
  final bool isProcessing;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback onCounter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.cardGap),
      padding: const EdgeInsets.all(AppSpacing.cardInnerMax),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _CustomerNameText(
                  booking: booking,
                  defaultLabel: l10n.artistRequestsCustomerName,
                  style: theme.textTheme.headlineSmall!.copyWith(
                    fontSize: AppTextSizes.cardTitle,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              StatusPill(
                label: l10n.myBookingsStatusPending,
                variant: StatusPillVariant.amber,
              ),
            ],
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.calendar_today,
            label: l10n.artistRequestsDateLabel,
            value: booking.date,
          ),
          _InfoRow(
            icon: Icons.event,
            label: l10n.artistRequestsEventTypeLabel,
            value: formatEventType(booking.eventType, l10n),
          ),
          _InfoRow(
            icon: Icons.location_on,
            label: l10n.artistRequestsLocationLabel,
            value:
                '${booking.locationText}, ${formatDistrict(booking.district)}',
          ),
          _InfoRow(
            icon: Icons.people,
            label: l10n.artistRequestsAudienceLabel,
            value: booking.audienceSize.toString(),
          ),
          if (booking.note.isNotEmpty)
            _InfoRow(
              icon: Icons.note,
              label: l10n.artistRequestsNoteLabel,
              value: booking.note,
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SmallPrimaryButton(
                  onPressed: isProcessing ? null : onAccept,
                  child: Text(l10n.artistRequestsAccept),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: SmallQuietButton(
                  onPressed: isProcessing ? null : onDecline,
                  child: Text(l10n.artistRequestsDecline),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: SmallSecondaryButton(
                  onPressed: isProcessing ? null : onCounter,
                  child: Text(l10n.artistRequestsCounter),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SyncChip(state: isProcessing ? SyncState.syncing : SyncState.synced),
        ],
      ),
    );
  }
}

class _BookingHistoryCard extends StatelessWidget {
  const _BookingHistoryCard({
    required this.booking,
    required this.isProcessing,
    this.onComplete,
  });

  final Booking booking;
  final bool isProcessing;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    String statusLabel;
    StatusPillVariant statusVariant;

    switch (booking.status) {
      case BookingStatus.accepted:
        statusLabel = l10n.myBookingsStatusAccepted;
        statusVariant = StatusPillVariant.riverTint;
        break;
      case BookingStatus.declined:
        statusLabel = l10n.myBookingsStatusDeclined;
        statusVariant = StatusPillVariant.sand;
        break;
      case BookingStatus.counterOffered:
        statusLabel = l10n.myBookingsStatusCounterOffered;
        statusVariant = StatusPillVariant.sand;
        break;
      case BookingStatus.completed:
        statusLabel = l10n.myBookingsStatusCompleted;
        statusVariant = StatusPillVariant.riverTint;
        break;
      case BookingStatus.cancelled:
        statusLabel = l10n.myBookingsStatusCancelled;
        statusVariant = StatusPillVariant.sand;
        break;
      default:
        statusLabel = '';
        statusVariant = StatusPillVariant.sand;
    }

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.cardGap),
      padding: const EdgeInsets.all(AppSpacing.cardInnerMax),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _CustomerNameText(
                  booking: booking,
                  defaultLabel: l10n.artistRequestsCustomerName,
                  style: theme.textTheme.headlineSmall!.copyWith(
                    fontSize: AppTextSizes.cardTitle,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              StatusPill(label: statusLabel, variant: statusVariant),
            ],
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.calendar_today,
            label: l10n.myBookingsDateLabel,
            value: booking.date,
          ),
          _InfoRow(
            icon: Icons.event,
            label: l10n.artistRequestsEventTypeLabel,
            value: formatEventType(booking.eventType, l10n),
          ),
          _InfoRow(
            icon: Icons.location_on,
            label: l10n.artistRequestsLocationLabel,
            value:
                '${booking.locationText}, ${formatDistrict(booking.district)}',
          ),
          if (booking.offeredPrice != null)
            _InfoRow(
              icon: Icons.currency_rupee,
              label: 'Offered Price',
              value: 'Rs. ${booking.offeredPrice}',
            ),
          if (booking.status == BookingStatus.counterOffered)
            StatusPill(
              label: 'Counter offered: ₹${booking.offeredPrice}',
              variant: StatusPillVariant.sand,
            ),
          if (booking.status == BookingStatus.completed)
            StatusPill(
              label: '★ 5 from Dipankar',
              variant: StatusPillVariant.riverTint,
            ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (onComplete != null)
                SmallPrimaryButton(
                  onPressed: isProcessing ? null : onComplete,
                  child: Text(l10n.myBookingsActionComplete),
                ),
              if (onComplete != null) const SizedBox(width: 8),
              SyncChip(
                state: isProcessing ? SyncState.syncing : SyncState.synced,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.muted),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: theme.textTheme.bodySmall!.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodySmall!.copyWith(
                fontSize: 12.5,
                color: AppColors.ink,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
