import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:dhulia/core/errors/app_error.dart';
import 'package:dhulia/core/utils/stale_label.dart';
import 'package:dhulia/features/artists/data/static_data.dart';
import 'package:dhulia/features/artists/presentation/artist_card.dart';
import 'package:dhulia/features/artists/presentation/home_artists_provider.dart';
import 'package:dhulia/l10n/app_localizations.dart';

class CustomerHomeScreen extends ConsumerStatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  ConsumerState<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen> {
  final _searchController = TextEditingController();
  final _budgetController = TextEditingController();
  final _scrollController = ScrollController();
  String? _selectedDistrict;
  DateTime? _selectedEventDate;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels < position.maxScrollExtent - 200) return;
    final current = ref.read(homeArtistsProvider).valueOrNull;
    if (current == null || !current.hasMore || current.isLoadingMore) return;
    ref.read(homeArtistsProvider.notifier).loadMore(filters: ref.read(discoveryFiltersProvider));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final asyncState = ref.watch(homeArtistsProvider);
    final filters = ref.watch(discoveryFiltersProvider);
    final districtsAsync = ref.watch(districtDataProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.homeTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(discoveryFiltersProvider.notifier).setNamePrefix(null);
                        },
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (value) {
                ref.read(discoveryFiltersProvider.notifier).setNamePrefix(
                      value.isEmpty ? null : value.trim(),
                    );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text(l10n.filterCategory, style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(width: 8),
                  const Text('(tap to filter)', style: TextStyle(fontSize: 12, color: Colors.grey)),
                ]),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: Text(l10n.filterAll),
                      selected: filters.categories.isEmpty,
                      onSelected: (_) => ref.read(discoveryFiltersProvider.notifier).clearFilters(),
                    ),
                    ...artistCategories.map((key) {
                      final selected = filters.categories.contains(key);
                      return FilterChip(
                        label: Text(categoryLabel(key, l10n)),
                        selected: selected,
                        onSelected: (_) => ref.read(discoveryFiltersProvider.notifier).toggleCategory(key),
                      );
                    }),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.filtersLabel, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: districtsAsync.when(
                          data: (data) => DropdownMenu<String?>(
                          initialSelection: _selectedDistrict ?? filters.district,
                          hintText: l10n.filterDistrict,
                          onSelected: (value) {
                            _selectedDistrict = value;
                            ref
                                .read(discoveryFiltersProvider.notifier)
                                .setDistrict(value == null || value.isEmpty ? null : value);
                          },
                          dropdownMenuEntries: [
                            DropdownMenuEntry<String?>(
                              value: null,
                              label: l10n.filterAll,
                            ),
                            ...data.allDistricts.map((district) {
                              return DropdownMenuEntry<String?>(value: district, label: district);
                            }),
                          ],
                        ),
                        loading: () => Text(l10n.filterDistrict),
                        error: (_, __) => Text(l10n.filterDistrict),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _budgetController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: l10n.budgetHint,
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                        onSubmitted: (value) {
                          final price = int.tryParse(value.trim());
                          ref.read(discoveryFiltersProvider.notifier).setPriceMax(price);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: groupSizes.map((key) {
                    final selected = filters.groupSize == key;
                    return FilterChip(
                      label: Text(categoryLabel(key, l10n)),
                      selected: selected,
                      onSelected: (_) =>
                          ref.read(discoveryFiltersProvider.notifier).setGroupSize(selected ? null : key),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: Row(
                children: [
                  Text(l10n.filterEventDate, style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedEventDate ?? DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 548)),
                        );
                        if (picked != null) {
                          _selectedEventDate = picked;
                          final iso = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                          ref.read(discoveryFiltersProvider.notifier).setEventDate(iso);
                        }
                      },
                      child: Text(_selectedEventDate == null
                          ? l10n.filterEventDateHint
                          : '${_selectedEventDate!.year}-${_selectedEventDate!.month.toString().padLeft(2, '0')}-${_selectedEventDate!.day.toString().padLeft(2, '0')}'),
                    ),
                  ),
                  if (_selectedEventDate != null)
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _selectedEventDate = null;
                        ref.read(discoveryFiltersProvider.notifier).setEventDate(null);
                      },
                    ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Expanded(
            child: asyncState.when(
              data: (state) => _buildList(l10n, state, ref),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) {
                final appError = error is AppError ? error : mapFirebaseException(error);
                return OverflowBox(
                  maxHeight: double.infinity,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(appError.localizedMessage(l10n), textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => ref
                              .read(homeArtistsProvider.notifier)
                              .refresh(filters: ref.read(discoveryFiltersProvider)),
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      );
    }

  Widget _buildList(AppLocalizations l10n, HomeArtistsState state, WidgetRef ref) {
    if (state.isLoadingMore && state.artists.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.offlineEmpty) {
      return OverflowBox(
        maxHeight: double.infinity,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              Text(l10n.offlineEmpty, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => ref.read(homeArtistsProvider.notifier).refresh(filters: ref.read(discoveryFiltersProvider)),
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    if (state.error != null) {
      return OverflowBox(
        maxHeight: double.infinity,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(state.error!.localizedMessage(l10n), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => ref.read(homeArtistsProvider.notifier).refresh(filters: ref.read(discoveryFiltersProvider)),
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    if (state.artists.isEmpty) {
      return OverflowBox(
        maxHeight: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.people_outline, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(l10n.noArtists, style: const TextStyle(fontSize: 16)),
          ],
        ),
      );
    }

    return Column(
      children: [
        if (state.isFromCache && state.lastUpdated != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: StaleLabel(lastUpdated: state.lastUpdated),
          ),
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            itemCount: state.artists.length + (state.hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == state.artists.length) {
                if (state.isLoadingMore) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                return Align(
                  child: FilledButton(
                    onPressed: state.hasMore
                        ? () => ref.read(homeArtistsProvider.notifier)
                            .loadMore(filters: ref.read(discoveryFiltersProvider))
                        : null,
                    child: Text(l10n.loadMore),
                  ),
                );
              }
              return ArtistCard(
                artist: state.artists[index],
                onTap: () => context.push('/artist/${state.artists[index].id}'),
              );
            },
          ),
        ),
      ],
    );
  }
}
