import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dhulia/core/sync/sync_state.dart';
import 'package:dhulia/l10n/app_localizations.dart';

class SyncChip extends ConsumerWidget {
  const SyncChip({super.key, required this.state, this.onRetry});

  final SyncState state;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final (label, color, icon) = switch (state) {
      SyncState.pendingSync => (
          l10n.syncStatePending,
          theme.colorScheme.secondaryContainer,
          Icons.schedule,
        ),
      SyncState.syncing => (
          l10n.syncStateSyncing,
          theme.colorScheme.primaryContainer,
          Icons.sync,
        ),
      SyncState.failed => (
          l10n.syncStateFailed,
          theme.colorScheme.errorContainer,
          Icons.error_outline,
        ),
      SyncState.synced => (
        l10n.syncStateSynced,
        theme.colorScheme.surfaceContainerHighest,
        Icons.check_circle,
      ),
    };

    return InkWell(
      onTap: onRetry,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: theme.colorScheme.onSurface),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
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