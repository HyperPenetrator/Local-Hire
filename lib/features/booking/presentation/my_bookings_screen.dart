import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dhulia/core/sync/sync_state.dart';
import 'package:dhulia/core/widgets.dart';
import 'package:dhulia/features/artists/presentation/artist_profile_editor_screen.dart'
    show artistProfileProvider;
import 'package:dhulia/features/auth/presentation/auth_controller.dart';
import 'package:dhulia/features/booking/domain/booking_model.dart';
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

  String? get _currentAuthUid {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadBookings({bool loadMore = false, bool force = false}) async {
    if (_isLoadingMore && !force) return;
    if (loadMore && (!_hasMore || _lastCursor == null)) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final authUser = ref.read(authControllerProvider).user;
      final prefs = ref.read(app_main.sharedPreferencesProvider);
      final prefUserId = prefs.getString('userId');
      final firebaseUid = _currentAuthUid;
      final customerId = (authUser?.uid != null && authUser!.uid.isNotEmpty)
          ? authUser.uid
          : (firebaseUid != null && firebaseUid.isNotEmpty)
              ? firebaseUid
              : (prefUserId != null && prefUserId.isNotEmpty)
                  ? prefUserId
                  : '';

      if (customerId.isEmpty) return;

      final repository = ref.read(app_main.bookingRepositoryProvider);
      final page = await repository.getCustomerBookings(
        customerId: customerId,
        startAfterCursor: loadMore ? _lastCursor : null,
        options: null,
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
    } catch (e) {
      debugPrint('MY BOOKINGS LOAD ERROR: $e');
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

  Color _statusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return AppColors.muted;
      case BookingStatus.accepted:
        return AppColors.river;
      case BookingStatus.declined:
        return AppColors.red;
      case BookingStatus.counterOffered:
        return AppColors.muted;
      case BookingStatus.completed:
        return AppColors.riverTint;
      case BookingStatus.cancelled:
        return AppColors.line;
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
            child: Text(l10n.retry),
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
        _loadBookings(force: true);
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
        await _loadBookings(force: true);
        if (mounted) {
          final updatedBooking = booking.copyWith(status: BookingStatus.completed);
          _showReviewDialog(updatedBooking);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorUnknown)),
        );
      }
    }
  }

  Future<void> _acceptCounterOffer(Booking booking) async {
    try {
      final repository = ref.read(app_main.bookingRepositoryProvider);
      await repository.updateBookingStatus(
        bookingId: booking.id,
        newStatus: BookingStatus.accepted,
        actorUid: booking.customerId,
      );
      if (mounted) {
        _loadBookings(force: true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorUnknown)),
        );
      }
    }
  }

  Future<void> _declineCounterOffer(Booking booking) async {
    try {
      final repository = ref.read(app_main.bookingRepositoryProvider);
      await repository.updateBookingStatus(
        bookingId: booking.id,
        newStatus: BookingStatus.declined,
        actorUid: booking.customerId,
      );
      if (mounted) {
        _loadBookings(force: true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorUnknown)),
        );
      }
    }
  }

  Future<void> _showReviewDialog(Booking booking) async {
    final l10n = AppLocalizations.of(context);
    int selectedRating = 5;
    final textController = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.writeReview),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.reviewRatingLabel, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final starIndex = index + 1;
                    return InkWell(
                      onTap: () {
                        setDialogState(() {
                          selectedRating = starIndex;
                        });
                      },
                      borderRadius: AppRadii.full,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                        child: Icon(
                          starIndex <= selectedRating ? Icons.star : Icons.star_border,
                          color: AppColors.gold,
                          size: 32,
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: textController,
                  maxLines: 3,
                  maxLength: 300,
                  decoration: InputDecoration(
                    hintText: l10n.reviewTextHint,
                    border: const OutlineInputBorder(
                      borderSide: AppBorders.line,
                      borderRadius: AppRadii.formField,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.myBookingsActionCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.phoneSave),
            ),
          ],
        ),
      ),
    );

    if (submitted != true) return;

    try {
      final reviewRepo = ref.read(app_main.reviewRepositoryProvider);
      await reviewRepo.submitReview(
        reviewId: booking.id,
        bookingId: booking.id,
        artistId: booking.artistId,
        customerId: booking.customerId,
        rating: selectedRating,
        text: textController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.reviewSubmitted)),
        );
        _loadBookings(force: true);
      }
    } catch (e, stack) {
      debugPrint('SUBMIT REVIEW ERROR: $e\n$stack');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).errorUnknown)),
        );
      }
    }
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
      return date.isBefore(todayMidnight) ||
          (date.year == today.year && date.month == today.month && date.day == today.day);
    } catch (_) {
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authControllerProvider, (_, next) {
      if (next.user?.uid != null) {
        _loadBookings(force: true);
      }
    });

    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.myBookingsTitle,
          style: TextStyle(
            fontFamily: AppFonts.heading,
            fontSize: AppTextSizes.wordmark,
            color: AppColors.red,
          ),
        ),
      ),
      body: OfflineBanner(
        child: RefreshIndicator(
          onRefresh: () => _loadBookings(force: true),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const GamosaBand(),
            Expanded(
              child: _bookings.isEmpty && !_isLoadingMore
                  ? SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Container(
                        height: MediaQuery.of(context).size.height * 0.7,
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.calendar_month_outlined, size: 48, color: AppColors.muted),
                            const SizedBox(height: 12),
                            Text(l10n.myBookingsEmpty, textAlign: TextAlign.center, style: const TextStyle(fontSize: AppTextSizes.body)),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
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
                  final statusColor = _statusColor(booking.status);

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
                                child: _ArtistNameText(
                                  booking: booking,
                                  style: theme.textTheme.titleMedium!,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.1),
                                  borderRadius: AppRadii.md,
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
                              Icon(Icons.calendar_today, size: 16, color: AppColors.muted),
                              const SizedBox(width: 6),
                              Text(
                                '${l10n.myBookingsDateLabel}: ${booking.date}',
                                style: TextStyle(fontSize: AppTextSizes.body, color: AppColors.muted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.location_on, size: 16, color: AppColors.muted),
                              const SizedBox(width: 6),
                              Text(
                                '${booking.locationText}, ${booking.district}',
                                style: TextStyle(fontSize: AppTextSizes.body, color: AppColors.muted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.event, size: 16, color: AppColors.muted),
                              const SizedBox(width: 6),
                              Text(
                                '$statusLabel • ${booking.eventType}',
                                style: TextStyle(fontSize: AppTextSizes.body, color: AppColors.muted),
                              ),
                            ],
                          ),
                          if (booking.offeredPrice != null) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.currency_rupee, size: 16, color: AppColors.muted),
                                const SizedBox(width: 6),
                                Text(
                                  '${l10n.myBookingsOfferedPrice}: Rs. ${booking.offeredPrice}',
                                  style: TextStyle(fontSize: AppTextSizes.body, color: AppColors.muted),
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
                              if (booking.status == BookingStatus.counterOffered) ...[
                                FilledButton(
                                  onPressed: () => _acceptCounterOffer(booking),
                                  child: Text(l10n.myBookingsActionAccept),
                                ),
                                const SizedBox(width: 6),
                                TextButton(
                                  onPressed: () => _declineCounterOffer(booking),
                                  child: Text(l10n.myBookingsActionDeclineCounter),
                                ),
                              ],
                              if (booking.status == BookingStatus.accepted)
                                FilledButton(
                                  onPressed: () => _completeBooking(booking),
                                  child: Text(l10n.myBookingsActionComplete),
                                ),
                              if (booking.status == BookingStatus.completed)
                                FilledButton.icon(
                                  onPressed: () => _showReviewDialog(booking),
                                  icon: const Icon(Icons.star, size: 18),
                                  label: Text(l10n.writeReview),
                                ),
                              const SizedBox(width: 8),
                              const SyncChip(
                                state: SyncState.synced,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        )
      ),
    ),
      bottomNavigationBar: const AppBottomNavigation(
        variant: BottomNavVariant.customer,
        currentIndex: 2,
      ),
    );
  }
}

class _ArtistNameText extends ConsumerWidget {
  const _ArtistNameText({
    required this.booking,
    required this.style,
  });

  final Booking booking;
  final TextStyle style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (booking.artistName != null && booking.artistName!.trim().isNotEmpty) {
      return Text(
        booking.artistName!,
        style: style,
        overflow: TextOverflow.ellipsis,
      );
    }

    final artistAsync = ref.watch(artistProfileProvider(booking.artistId));
    final displayName = artistAsync.when(
      data: (artist) => (artist?.name != null && artist!.name.trim().isNotEmpty)
          ? artist.name
          : 'Artist',
      loading: () => 'Artist',
      error: (_, __) => 'Artist',
    );

    return Text(
      displayName,
      style: style,
      overflow: TextOverflow.ellipsis,
    );
  }
}

