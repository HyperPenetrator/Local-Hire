import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dhulia/core/sync/sync_chip.dart';
import 'package:dhulia/core/sync/sync_state.dart';
import 'package:dhulia/l10n/app_localizations.dart';

void main() {
  group('SyncChip', () {
    Widget createTestWidget(SyncState state) {
      return ProviderScope(
        child: MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: SyncChip(state: state)),
        ),
      );
    }

    testWidgets('B2: shows Pending sync chip for pendingSync state', (tester) async {
      await tester.pumpWidget(createTestWidget(SyncState.pendingSync));
      await tester.pump();

      expect(find.text('Pending sync'), findsOneWidget);
      expect(find.byIcon(Icons.schedule), findsOneWidget);
    });

    testWidgets('B2: shows Syncing… chip for syncing state', (tester) async {
      await tester.pumpWidget(createTestWidget(SyncState.syncing));
      await tester.pump();

      expect(find.text('Syncing…'), findsOneWidget);
      expect(find.byIcon(Icons.sync), findsOneWidget);
    });

    testWidgets('B2: shows Failed chip for failed state', (tester) async {
      await tester.pumpWidget(createTestWidget(SyncState.failed));
      await tester.pump();

      expect(find.text('Failed'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('B2: shows Synced chip for synced state', (tester) async {
      await tester.pumpWidget(createTestWidget(SyncState.synced));
      await tester.pump();

      expect(find.text('Synced'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('B2: calls onRetry when tapped in failed state', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SyncChip(
                state: SyncState.failed,
                onRetry: () => tapped = true,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byType(SyncChip));
      await tester.pump();

      expect(tapped, isTrue);
    });
  });
}