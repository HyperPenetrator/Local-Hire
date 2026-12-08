import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_tokens.dart';
import '../../core/sync/sync_state.dart';
import '../../l10n/app_localizations.dart';
import 'chips.dart';

class SyncChip extends ConsumerWidget {
  const SyncChip({super.key, required this.state, this.onRetry});

  final SyncState state;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final (label, variant, icon) = switch (state) {
      SyncState.pendingSync => (
          l10n.syncStatePending,
          StatusPillVariant.amber,
          Icons.schedule,
        ),
      SyncState.syncing => (
          l10n.syncStateSyncing,
          StatusPillVariant.riverTint,
          Icons.sync,
        ),
      SyncState.failed => (
          l10n.syncStateFailed,
          StatusPillVariant.amber,
          Icons.error_outline,
        ),
      SyncState.synced => (
          l10n.syncStateSynced,
          StatusPillVariant.sand,
          Icons.check_circle,
        ),
    };

    return InkWell(
      onTap: onRetry,
      borderRadius: AppRadii.pill,
      child: StatusPill(
        label: label,
        variant: variant,
        icon: icon,
      ),
    );
  }
}

extension SyncStateLabel on SyncState {
  String get label {
    switch (this) {
      case SyncState.pendingSync:
        return 'Pending sync';
      case SyncState.syncing:
        return 'Syncing…';
      case SyncState.failed:
        return 'Failed';
      case SyncState.synced:
        return 'Synced';
    }
  }
}
