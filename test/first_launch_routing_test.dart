import 'package:dhulia/core/connectivity/connectivity_service.dart';
import 'package:dhulia/core/routing/app_router.dart';
import 'package:dhulia/core/routing/locale_controller.dart';
import 'package:dhulia/features/artists/presentation/customer_home_screen.dart';
import 'package:dhulia/features/auth/data/fake_auth_repository.dart';
import 'package:dhulia/features/auth/data/fake_user_repository.dart';
import 'package:dhulia/features/auth/domain/user_model.dart';
import 'package:dhulia/features/auth/presentation/auth_controller.dart';
import 'package:dhulia/features/auth/presentation/language_picker_screen.dart';
import 'package:dhulia/main.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MockConnectivity extends Mock implements Connectivity {}

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class MockUser extends Mock implements User {}

class _FakeConnectivityService extends ConnectivityService {
  _FakeConnectivityService() : super(connectivity: MockConnectivity(), firestore: MockFirebaseFirestore());

  @override
  Stream<bool> get isOnline => Stream.value(true);
}

FakeAuthRepository _signedInAuth() {
  final auth = FakeAuthRepository();
  final user = MockUser();
  when(() => user.uid).thenReturn('u1');
  when(() => user.displayName).thenReturn('Qwi');
  auth.setUser(user);
  return auth;
}

Future<FakeUserRepository> _signedInUserRepository() async {
  final repo = FakeUserRepository();
  await repo.seedUser(AppUser(
    uid: 'u1',
    name: 'Qwi',
    phone: '',
    role: UserRole.customer,
    language: 'en',
    createdAt: DateTime.now(),
  ));
  return repo;
}

void main() {
  testWidgets('first launch shows language picker', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final auth = _signedInAuth();
    final userRepo = await _signedInUserRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          connectivityServiceProvider.overrideWithValue(_FakeConnectivityService()),
          authRepositoryProvider.overrideWithValue(auth),
          userRepositoryProvider.overrideWithValue(userRepo),
        ],
        child: const DhuliaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LanguagePickerScreen), findsOneWidget);
    expect(find.byType(CustomerHomeScreen), findsNothing);
  });

  testWidgets('subsequent launch goes to Home', (tester) async {
    SharedPreferences.setMockInitialValues({kLocaleCodeKey: 'en'});
    final prefs = await SharedPreferences.getInstance();
    final auth = _signedInAuth();
    final userRepo = await _signedInUserRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          connectivityServiceProvider.overrideWithValue(_FakeConnectivityService()),
          authRepositoryProvider.overrideWithValue(auth),
          userRepositoryProvider.overrideWithValue(userRepo),
        ],
        child: const DhuliaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CustomerHomeScreen), findsOneWidget);
    expect(find.byType(LanguagePickerScreen), findsNothing);
  });
}
