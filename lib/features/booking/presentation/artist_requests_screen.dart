import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dhulia/core/sync/sync_chip.dart';
import 'package:dhulia/core/sync/sync_state.dart';
import 'package:dhulia/features/booking/domain/booking_model.dart';
import 'package:dhulia/features/booking/domain/booking_repository.dart';
import 'package:dhulia/l10n/app_localizations.dart';
import 'package:dhulia/main.dart' as app_main;

class ArtistRequestsScreen extends ConsumerStatefulWidget {
  const ArtistRequestsScreen({super.key});

  @override
  ConsumerState<ArtistRequestsScreen> createState() => _ArtistRequestsScreenState();
}

class _ArtistRequestsScreenState extends ConsumerState<ArtistRequestsScreen> {
  String? _lastCursor;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  final List<Booking> _bookings = [];
  final Set<String> _processingIds = {};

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
      final artistId = prefs.getString('userId') ?? '';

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

  String _statusLabel(BookingStatus status, AppLocalizations l10n) {
    switch (status) {
      case BookingStatus.pending:
        return l10n.artistRequestsTitle; // "Requests" for pending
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
          SnackBar(content: Text(AppLocalizations.of(context).artistRequestsAcceptSuccess)),
        );
        _loadBookings();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).bookingActionFailed)),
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
          SnackBar(content: Text(AppLocalizations.of(context).artistRequestsDeclineSuccess)),
        );
        _loadBookings();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).bookingActionFailed)),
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
          SnackBar(content: Text(AppLocalizations.of(context).artistRequestsCounterSuccess)),
        );
        _loadBookings();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).bookingActionFailed)),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final pendingBookings = _bookings.where((b) => b.status == BookingStatus.pending).toList();
    final otherBookings = _bookings.where((b) => b.status != BookingStatus.pending).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.artistRequestsTitle)),
      body: pendingBookings.isEmpty && otherBookings.isEmpty && !_isLoadingMore
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(l10n.artistRequestsEmpty, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
                ],
              ),
            )
          : ListView(
              children: [
                if (pendingBookings.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      l10n.artistRequestsTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  ...pendingBookings.map((booking) => _BookingRequestCard(
                        booking: booking,
                        isProcessing: _processingIds.contains(booking.id),
                        onAccept: () => _acceptBooking(booking),
                        onDecline: () => _declineBooking(booking),
                        onCounter: () => _counterOffer(booking),
                      )),
                ],
                if (otherBookings.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      l10n.myBookingsTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  ...otherBookings.map((booking) => _BookingHistoryCard(
                        booking: booking,
                        isProcessing: _processingIds.contains(booking.id),
                        onComplete: booking.status == BookingStatus.accepted && isDatePast(booking.date)
                            ? () => _completeBooking(booking)
                            : null,
                      )),
                ],
                if (_hasMore)
                  Center(
                    child: TextButton(
                      onPressed: _isLoadingMore ? null : () => _loadBookings(loadMore: true),
                      child: _isLoadingMore
                          ? const CircularProgressIndicator()
                          : Text(l10n.loadMore),
                    ),
                  ),
              ],
            ),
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
                    l10n.artistRequestsCustomerName,
                    style: theme.textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    l10n.myBookingsStatusPending,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _InfoRow(icon: Icons.calendar_today, label: l10n.artistRequestsDateLabel, value: booking.date),
            _InfoRow(icon: Icons.event, label: l10n.artistRequestsEventTypeLabel, value: booking.eventType),
            _InfoRow(icon: Icons.location_on, label: l10n.artistRequestsLocationLabel, value: '${booking.locationText}, ${booking.district}'),
            _InfoRow(icon: Icons.people, label: l10n.artistRequestsAudienceLabel, value: booking.audienceSize.toString()),
            if (booking.note.isNotEmpty)
              _InfoRow(icon: Icons.note, label: l10n.artistRequestsNoteLabel, value: booking.note),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: isProcessing ? null : onAccept,
                    child: Text(l10n.artistRequestsAccept),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: isProcessing ? null : onDecline,
                    child: Text(l10n.artistRequestsDecline),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: isProcessing ? null : onCounter,
                child: Text(l10n.artistRequestsCounter),
              ),
            ),
            const SizedBox(height: 8),
            SyncChip(state: isProcessing ? SyncState.syncing : SyncState.synced),
          ],
        ),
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
    Color statusColor;

    switch (booking.status) {
      case BookingStatus.accepted:
        statusLabel = l10n.myBookingsStatusAccepted;
        statusColor = theme.colorScheme.primary;
        break;
      case BookingStatus.declined:
        statusLabel = l10n.myBookingsStatusDeclined;
        statusColor = theme.colorScheme.error;
        break;
      case BookingStatus.counterOffered:
        statusLabel = l10n.myBookingsStatusCounterOffered;
        statusColor = theme.colorScheme.tertiary;
        break;
      case BookingStatus.completed:
        statusLabel = l10n.myBookingsStatusCompleted;
        statusColor = Colors.green;
        break;
      case BookingStatus.cancelled:
        statusLabel = l10n.myBookingsStatusCancelled;
        statusColor = theme.colorScheme.outline;
        break;
      default:
        statusLabel = '';
        statusColor = theme.colorScheme.onSurfaceVariant;
    }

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
                    booking.customerId, // TODO: Fetch customer name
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
            _InfoRow(icon: Icons.calendar_today, label: l10n.myBookingsDateLabel, value: booking.date),
            _InfoRow(icon: Icons.event, label: l10n.artistRequestsEventTypeLabel, value: booking.eventType),
            _InfoRow(icon: Icons.location_on, label: l10n.artistRequestsLocationLabel, value: '${booking.locationText}, ${booking.district}'),
            if (booking.offeredPrice != null)
              _InfoRow(icon: Icons.currency_rupee, label: 'Offered Price', value: 'Rs. ${booking.offeredPrice}'),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (onComplete != null)
                  FilledButton(
                    onPressed: isProcessing ? null : onComplete,
                    child: Text(l10n.myBookingsActionComplete),
                  ),
                const SizedBox(width: 8),
                SyncChip(state: isProcessing ? SyncState.syncing : SyncState.synced),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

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
          Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: theme.colorScheme.onSurfaceVariant),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurface),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
