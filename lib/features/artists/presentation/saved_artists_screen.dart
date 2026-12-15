import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dhulia/core/widgets.dart';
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
          l10n.savedTitle,
          style: TextStyle(
            fontFamily: AppFonts.heading,
            fontSize: AppTextSizes.wordmark,
            color: AppColors.red,
          ),
        ),
      ),
      body: OfflineBanner(
        child: Column(
          children: [
            const GamosaBand(),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.screenSide),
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
                        l10n.savedEmpty,
                        style: TextStyle(
                          fontFamily: AppFonts.heading,
                          fontSize: AppTextSizes.headline_sm,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.savedEmptySubtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppFonts.body,
                          fontSize: AppTextSizes.body,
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
      ),
      bottomNavigationBar: const AppBottomNavigation(
        variant: BottomNavVariant.customer,
        currentIndex: 1,
      ),
    );
  }
}
