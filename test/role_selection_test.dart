import 'package:dhulia/features/auth/data/fake_auth_repository.dart';
import 'package:dhulia/features/auth/data/fake_user_repository.dart';
import 'package:dhulia/features/artists/data/fake_artist_repository.dart';
import 'package:dhulia/features/auth/domain/user_model.dart';
import 'package:dhulia/features/auth/presentation/auth_controller.dart';
import 'package:dhulia/features/auth/presentation/phone_entry_screen.dart';
import 'package:dhulia/features/auth/presentation/role_selection_screen.dart';
import 'package:dhulia/core/routing/app_router.dart';
import 'package:dhulia/core/routing/locale_controller.dart';
import 'package:dhulia/l10n/app_localizations.dart';
import 'package:dhulia/main.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockUser extends Mock implements User {}

void main() {
  late FakeAuthRepository fakeAuth;
  late FakeUserRepository fakeUser;

  setUp(() {
    fakeAuth = FakeAuthRepository();
    fakeUser = FakeUserRepository();
    SharedPreferences.setMockInitialValues({kLocaleCodeKey: 'en'});
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    final prefs = await SharedPreferences.getInstance();
    final user = MockUser();
    when(() => user.uid).thenReturn('u1');
    when(() => user.displayName).thenReturn('Qwi');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(fakeAuth),
          userRepositoryProvider.overrideWithValue(fakeUser),
          artistRepositoryProvider.overrideWithValue(FakeArtistRepository()),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: AppRoutes.roleSelection,
                builder: (_, __) => const RoleSelectionScreen(),
              ),
              GoRoute(
                path: AppRoutes.phoneEntry,
                builder: (_, __) => const PhoneEntryScreen(),
              ),
            ],
            initialLocation: AppRoutes.roleSelection,
          ),
        ),
      ),
    );
    fakeAuth.setUser(user);
    await fakeUser.seedUser(AppUser(
      uid: 'u1',
      name: '',
      phone: '',
      role: null,
      language: 'en',
      createdAt: DateTime.now(),
    ));
    // Trigger AuthController.build() (it subscribes to the auth stream) and
    // wait for the async _onAuthChanged to populate state.user before tests
    // interact with the screen.
    final scope = tester.firstElement(find.byType(MaterialApp));
    final container = ProviderScope.containerOf(scope);
    container.read(authControllerProvider);
    for (var i = 0; i < 100; i++) {
      await tester.pumpAndSettle();
      if (container.read(authControllerProvider).user != null) break;
    }
  }

  testWidgets('saving role and name updates the user doc and goes to phone entry',
      (tester) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    expect(find.byType(RoleSelectionScreen), findsOneWidget);

    await tester.enterText(find.byKey(const Key('name_field')), 'Bihu Dor');
    await tester.tap(find.byKey(const Key('role_artist')));
    await tester.tap(find.byKey(const Key('continue_button')));
    await tester.pumpAndSettle();

    expect(find.byType(PhoneEntryScreen), findsOneWidget);

    final saved = await fakeUser.getUser('u1');
    expect(saved?.role, UserRole.artist);
    expect(saved?.name, 'Bihu Dor');
  });

  testWidgets('shows validation error when name is empty', (tester) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('continue_button')));
    await tester.pumpAndSettle();

    expect(find.byType(RoleSelectionScreen), findsOneWidget);
    expect(find.text('Name is required'), findsOneWidget);
  });
}
