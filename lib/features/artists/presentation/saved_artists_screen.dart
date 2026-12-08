import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dhulia/core/widgets.dart';
import 'package:dhulia/core/widgets/bottom_navigation.dart';
import 'package:dhulia/l10n/app_localizations.dart';

class SavedArtistsScreen extends ConsumerWidget {
  const SavedArtistsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.bone,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Saved Artists',
          style: theme.textTheme.displayLarge,
        ),
      ),
      body: Column(
        children: [
          const GamosaBand(),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 64,
                      color: AppColors.muted,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No saved artists yet',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Explore artists and save your favorites to view them here.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavigation(
        variant: BottomNavVariant.customer,
        currentIndex: 1,
      ),
    );
  }
}
