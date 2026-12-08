import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dhulia/core/sync/sync_chip.dart';
import 'package:dhulia/core/sync/sync_state.dart';
import 'package:dhulia/core/widgets/bottom_navigation.dart';
import 'package:dhulia/features/booking/domain/booking_model.dart';
import 'package:dhulia/features/booking/domain/booking_repository.dart';
import 'package:dhulia/l10n/app_localizations.dart';
import 'package:dhulia/main.dart' as app_main;

class MyBookingsScreen extends ConsumerStatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  ConsumerState<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends ConsumerState<MyBookingsScreen> {
  String? _lastCursor;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  final List<Booking> _bookings = [];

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
      final prefs = ref.read(app_main.sharedPreferencesProvider);
      final customerId = prefs.getString('userId') ?? '';

      if (customerId.isEmpty) return;

      final repository = ref.read(app_main.bookingRepositoryProvider);
      final page = await repository.getCustomerBookings(
        customerId: customerId,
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

  String _statusLabel(BookingStatus status, AppLocalizations l10n) {
    switch (status) {
      case BookingStatus.pending:
        return l10n.myBookingsStatusPending;
      case BookingStatus.accepted:
        return l10n.myBookingsStatusAccepted;
      case BookingStatus.declined:
        return l10n.myBookingsStatusDeclined;
      case BookingStatus.counterOffered:
        return l10n.myBookingsStatusCounterOffered;
      case BookingStatus.completed:
        return l10n.myBookingsStatusCompleted;
      case BookingStatus.cancelled:
        return l10n.myBookingsStatusCancelled;
    }
  }

  Color _statusColor(BookingStatus status, ColorScheme colorScheme) {
    switch (status) {
      case BookingStatus.pending:
        return colorScheme.secondary;
      case BookingStatus.accepted:
        return colorScheme.primary;
      case BookingStatus.declined:
        return colorScheme.error;
      case BookingStatus.counterOffered:
        return colorScheme.tertiary;
      case BookingStatus.completed:
        return Colors.green;
      case BookingStatus.cancelled:
        return colorScheme.outline;
    }
  }

  Future<void> _cancelBooking(Booking booking) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.myBookingsCancelConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.retry), // Using retry as "No" - need a proper "No" string
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.myBookingsActionCancel),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final repository = ref.read(app_main.bookingRepositoryProvider);
      await repository.updateBookingStatus(
        bookingId: booking.id,
        newStatus: BookingStatus.cancelled,
        actorUid: booking.customerId,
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

    try {
      final repository = ref.read(app_main.bookingRepositoryProvider);
      await repository.updateBookingStatus(
        bookingId: booking.id,
        newStatus: BookingStatus.completed,
        actorUid: booking.customerId,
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myBookingsTitle)),
      body: _bookings.isEmpty && !_isLoadingMore
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_month_outlined, size: 48, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(l10n.myBookingsEmpty, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _bookings.length + (_hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _bookings.length) {
                  if (_isLoadingMore) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  return Center(
                    child: TextButton(
                      onPressed: () => _loadBookings(loadMore: true),
                      child: Text(l10n.loadMore),
                    ),
                  );
                }

                final booking = _bookings[index];
                final statusLabel = _statusLabel(booking.status, l10n);
                final statusColor = _statusColor(booking.status, theme.colorScheme);

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                booking.artistId, // TODO: Fetch artist name
                                style: theme.textTheme.titleMedium,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: statusColor),
                              ),
                              child: Text(
                                statusLabel,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: statusColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.calendar_today, size: 16, color: theme.colorScheme.onSurfaceVariant),
                            const SizedBox(width: 6),
                            Text(
                              '${l10n.myBookingsDateLabel}: ${booking.date}',
                              style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.location_on, size: 16, color: theme.colorScheme.onSurfaceVariant),
                            const SizedBox(width: 6),
                            Text(
                              '${booking.locationText}, ${booking.district}',
                              style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.event, size: 16, color: theme.colorScheme.onSurfaceVariant),
                            const SizedBox(width: 6),
                            Text(
                              '$statusLabel • ${booking.eventType}',
                              style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                        if (booking.offeredPrice != null) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.currency_rupee, size: 16, color: theme.colorScheme.onSurfaceVariant),
                              const SizedBox(width: 6),
                              Text(
                                'Offered Price: Rs. ${booking.offeredPrice}',
                                style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (booking.status == BookingStatus.pending)
                              TextButton(
                                onPressed: () => _cancelBooking(booking),
                                child: Text(l10n.myBookingsActionCancel),
                              ),
                            if (booking.status == BookingStatus.accepted && isDatePast(booking.date))
                              FilledButton(
                                onPressed: () => _completeBooking(booking),
                                child: Text(l10n.myBookingsActionComplete),
                              ),
                            const SizedBox(width: 8),
                            SyncChip(
                              state: SyncState.synced, // TODO: Get actual sync state from snapshot
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: const AppBottomNavigation(
        variant: BottomNavVariant.customer,
        currentIndex: 2,
      ),
    );
  }
}
