import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import 'package:dhulia/core/sync/sync_chip.dart';
import 'package:dhulia/core/sync/sync_state.dart';
import 'package:dhulia/core/widgets/bottom_navigation.dart';
import 'package:dhulia/core/widgets/gamosa_band.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/artists/presentation/artist_profile_editor_screen.dart';
import 'package:dhulia/features/auth/presentation/auth_controller.dart';
import 'package:dhulia/l10n/app_localizations.dart';
import 'package:dhulia/core/theme/app_tokens.dart';
import 'package:dhulia/main.dart' as main;

class ArtistAvailabilityCalendar extends ConsumerWidget {
  const ArtistAvailabilityCalendar({super.key, required this.artistId});

  final String artistId;

  Artist _defaultArtist(String artistId, WidgetRef ref) {
    final user = ref.read(authControllerProvider).user;
    final name = (user?.name ?? '').trim().isNotEmpty ? user!.name : 'Artist';
    return Artist(
      id: artistId,
      name: name,
      nameLower: name.toLowerCase(),
      categories: const ['categoriesBihuTroupe'],
      groupSize: 'groupSizeSolo',
      districts: const ['districtsKamrupMetropolitan'],
      priceFrom: 1000,
      priceNote: '',
      languages: const ['languagesAssamese'],
      bio: '',
      coverThumb: null,
      videoLinks: const [],
      phone: user?.phone ?? '',
      whatsapp: user?.phone ?? '',
      unavailableDates: const [],
      verified: false,
      ratingSum: 0,
      ratingCount: 0,
      hidden: false,
      photosCount: 0,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.availabilityLabel,
          style: TextStyle(
            fontFamily: AppFonts.heading,
            fontSize: AppTextSizes.wordmark,
            color: AppColors.red,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const GamosaBand(),
          const SizedBox(height: AppSpacing.appBarBottom),
          Expanded(child: _CalendarBody(artistId: artistId)),
        ],
      ),
      bottomNavigationBar: const AppBottomNavigation(
        variant: BottomNavVariant.artist,
        currentIndex: 1,
      ),
    );
  }
}

class _CalendarBody extends ConsumerStatefulWidget {
  const _CalendarBody({required this.artistId});

  final String artistId;

  @override
  ConsumerState<_CalendarBody> createState() => _CalendarBodyState();
}

class _CalendarBodyState extends ConsumerState<_CalendarBody> {
  late final ValueNotifier<List<DateTime>> _selectedDays;
  late LinkedHashSet<String> _unavailableDates;
  DateTime _focusedDay = DateTime.now();
  SyncState _syncState = SyncState.synced;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting();
    _selectedDays = ValueNotifier([]);
    _unavailableDates = LinkedHashSet<String>();
    _loadDates();
  }

  Future<void> _loadDates() async {
    final repo = ref.read(main.artistRepositoryProvider);
    final artist = await repo.getArtist(widget.artistId);
    if (mounted && artist != null) {
      setState(() {
        _loading = false;
        _unavailableDates = LinkedHashSet<String>.from(artist.unavailableDates);
        _selectedDays.value = artist.unavailableDates
            .map((d) => _parseIso(d))
            .where((d) => d != null)
            .cast<DateTime>()
            .toList();
      });
    } else if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _selectedDays.dispose();
    super.dispose();
  }

  DateTime? _parseIso(String iso) {
    try {
      final parts = iso.split('-');
      return DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    } catch (_) {
      return null;
    }
  }

  String _formatIso(DateTime d) =>
      "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

  bool _isUnavailable(DateTime d) => _unavailableDates.contains(_formatIso(d));

  bool _isPast(DateTime d) {
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    return d.isBefore(today);
  }

  bool _isEditable(DateTime d) => !_isPast(d);

  Future<void> _toggleDate(DateTime day) async {
    if (!_isEditable(day)) return;
    final iso = _formatIso(day);
    final repository = ref.read(main.artistRepositoryProvider);
    final wasUnavailable = _unavailableDates.contains(iso);

    setState(() {
      _syncState = SyncState.syncing;
      if (wasUnavailable) {
        _unavailableDates.remove(iso);
      } else {
        _unavailableDates.add(iso);
      }
    });

    try {
      if (wasUnavailable) {
        await repository.removeUnavailableDate(artistId: widget.artistId, date: iso);
      } else {
        await repository.addUnavailableDate(artistId: widget.artistId, date: iso);
      }
      if (mounted) setState(() => _syncState = SyncState.synced);

      // Sync with profile editor state
      if (mounted) {
        final editorNotifier = ref.read(artistProfileEditorProvider(widget.artistId).notifier);
        editorNotifier.updateUnavailableDates(_unavailableDates.toList());
      }
    } catch (e, stack) {
      debugPrint('TOGGLE DATE ERROR: $e\n$stack');
      if (mounted) {
        setState(() => _syncState = SyncState.failed);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Date error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final l10n = AppLocalizations.of(context);
    final today = DateTime.now();
    final firstDay = today;
    final lastDay = today.add(const Duration(days: 548));

    return Column(
      children: [
        const SizedBox(height: 12),
        TableCalendar(
          firstDay: firstDay,
          lastDay: lastDay,
          focusedDay: _focusedDay,
          selectedDayPredicate: (day) => _isUnavailable(day),
          calendarFormat: CalendarFormat.month,
          startingDayOfWeek: StartingDayOfWeek.monday,
          daysOfWeekVisible: true,
          onDaySelected: (selectedDay, focusedDay) {
            _focusedDay = focusedDay;
            _toggleDate(selectedDay);
          },
          calendarBuilders: CalendarBuilders(
            markerBuilder: (context, date, events) {
              if (_isUnavailable(date)) {
                return Positioned(
                  right: 1,
                  bottom: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.red,
                      shape: BoxShape.circle,
                    ),
                    width: 7,
                    height: 7,
                  ),
                );
              }
              return null;
            },
            dowBuilder: (context, day) {
              final label = DateFormat.E('en').format(day);
              return Center(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: AppTextSizes.chip,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            },
          ),
          headerVisible: true,
          headerStyle: const HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
            leftChevronIcon: Icon(Icons.chevron_left, size: 24),
            rightChevronIcon: Icon(Icons.chevron_right, size: 24),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(
                l10n.availabilityUnavailableDates,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.event_busy, size: 16, color: AppColors.red),
              const Spacer(),
              SyncChip(state: _syncState),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _unavailableDates.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.event_available, size: 48, color: AppColors.muted),
                      const SizedBox(height: 12),
                      Text(l10n.availabilityNoUnavailableDates),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _unavailableDates.length,
                  itemBuilder: (context, index) {
                    final date = _unavailableDates.elementAt(index);
                    return ListTile(
                      title: Text(date),
                      trailing: const Icon(Icons.close, size: 20),
                      onTap: () {
                        final d = _parseIso(date);
                        if (d != null) _toggleDate(d);
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
