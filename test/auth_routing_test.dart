import 'package:dhulia/core/routing/app_router.dart';
import 'package:dhulia/core/routing/locale_controller.dart';
import 'package:dhulia/core/connectivity/connectivity_service.dart';
import 'package:dhulia/features/artists/data/fake_artist_repository.dart';
import 'package:dhulia/features/auth/data/fake_auth_repository.dart';
import 'package:dhulia/features/auth/data/fake_user_repository.dart';
import 'package:dhulia/features/auth/domain/user_model.dart';
import 'package:dhulia/features/auth/presentation/auth_controller.dart';
import 'package:dhulia/features/auth/presentation/phone_entry_screen.dart';
import 'package:dhulia/features/auth/presentation/role_selection_screen.dart';
import 'package:dhulia/features/auth/presentation/sign_in_screen.dart';
import 'package:dhulia/features/artists/presentation/customer_home_screen.dart';
import 'package:dhulia/main.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MockUser extends Mock implements User {}

class MockConnectivity extends Mock implements Connectivity {}

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class _FakeConnectivityService extends ConnectivityService {
  _FakeConnectivityService()
      : super(connectivity: MockConnectivity(), firestore: MockFirebaseFirestore());

  @override
  Stream<bool> get isOnline => Stream.value(true);
}

void main() {
  late FakeAuthRepository fakeAuth;
  late FakeUserRepository fakeUser;
  late FakeArtistRepository fakeArtist;

  setUp(() {
    fakeAuth = FakeAuthRepository();
    fakeUser = FakeUserRepository();
    fakeArtist = FakeArtistRepository();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({kLocaleCodeKey: 'en'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          connectivityServiceProvider.overrideWithValue(_FakeConnectivityService()),
          authRepositoryProvider.overrideWithValue(fakeAuth),
          userRepositoryProvider.overrideWithValue(fakeUser),
          artistRepositoryProvider.overrideWithValue(fakeArtist),
        ],
        child: const DhuliaApp(),
      ),
    );
  }

  testWidgets('signed out redirects to sign-in', (tester) async {
    await pumpApp(tester);
    fakeAuth.setUser(null);
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.byType(CustomerHomeScreen), findsNothing);
  });

  testWidgets('signed in without a role redirects to role selection',
      (tester) async {
    await pumpApp(tester);
    final user = MockUser();
    when(() => user.uid).thenReturn('u1');
    when(() => user.displayName).thenReturn('Qwi');
    fakeAuth.setUser(user);
    await tester.pumpAndSettle();
    expect(find.byType(RoleSelectionScreen), findsOneWidget);
    expect(find.byType(SignInScreen), findsNothing);
  });

  testWidgets('signed in with a role redirects to Home', (tester) async {
    await pumpApp(tester);
    final user = MockUser();
    when(() => user.uid).thenReturn('u1');
    when(() => user.displayName).thenReturn('Qwi');
    fakeAuth.setUser(user);
    await fakeUser.seedUser(AppUser(
      uid: 'u1',
      name: 'Qwi',
      phone: '',
      role: UserRole.customer,
      language: 'en',
      createdAt: DateTime.now(),
    ));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    expect(find.byType(CustomerHomeScreen), findsOneWidget);
    expect(find.byType(RoleSelectionScreen), findsNothing);
  });

  testWidgets('signed out user on Home is sent back to sign-in', (tester) async {
    await pumpApp(tester);
    final user = MockUser();
    when(() => user.uid).thenReturn('u1');
    when(() => user.displayName).thenReturn('Qwi');
    fakeAuth.setUser(user);
    await fakeUser.seedUser(AppUser(
      uid: 'u1',
      name: 'Qwi',
      phone: '',
      role: UserRole.customer,
      language: 'en',
      createdAt: DateTime.now(),
    ));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    expect(find.byType(CustomerHomeScreen), findsOneWidget);

    fakeAuth.setUser(null);
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);
  });
}
