import 'package:flutter/material.dart';

import 'package:dhulia/core/theme/app_tokens.dart';
import 'package:dhulia/l10n/app_localizations.dart';

/// Heart toggle used on artist cards and the artist detail screen.
///
/// Filled = favourited (offline, optimistic). Tapping toggles the favourite;
/// callers handle the Firestore write so the UI updates immediately.
class FavouriteHeart extends StatelessWidget {
  const FavouriteHeart({
    super.key,
    required this.isFavourited,
    required this.onTap,
    this.size = 24,
  });

  final bool isFavourited;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final semantics = isFavourited
        ? l10n.favouriteRemove
        : l10n.favouriteAdd;

    return Semantics(
      button: true,
      label: semantics,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.full,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: SizedBox(
            width: AppSpacing.minTapTarget,
            height: AppSpacing.minTapTarget,
            child: Center(
              child: Icon(
                isFavourited ? Icons.favorite : Icons.favorite_border,
                size: size,
                color: isFavourited ? AppColors.red : AppColors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
