import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:dhulia/core/theme/app_tokens.dart';
import 'package:dhulia/l10n/app_localizations.dart';

const Duration kStaleThreshold = Duration(days: 30);

bool isStale(DateTime? lastUpdated) {
  if (lastUpdated == null) return true;
  return DateTime.now().difference(lastUpdated) > kStaleThreshold;
}

class StaleLabel extends StatelessWidget {
  const StaleLabel({super.key, required this.lastUpdated});

  final DateTime? lastUpdated;

  @override
  Widget build(BuildContext context) {
    if (lastUpdated == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final formatted = DateFormat.yMd().add_jm().format(lastUpdated!);

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        '${l10n.lastUpdatedLabel} $formatted',
        style: TextStyle(
          fontSize: AppTextSizes.chip,
          color: AppColors.muted,
        ),
      ),
    );
  }
}