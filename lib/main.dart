import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import 'package:dhulia/firebase_options.dart';

import 'package:dhulia/core/connectivity/connectivity_service.dart';
import 'package:dhulia/core/connectivity/offline_banner.dart';
import 'package:dhulia/core/errors/crashlytics_reporter.dart';
import 'package:dhulia/core/firestore/firestore_settings.dart';
import 'package:dhulia/core/routing/app_router.dart';
import 'package:dhulia/core/routing/locale_controller.dart';
import 'package:dhulia/core/theme/app_theme.dart';
import 'package:dhulia/features/auth/data/auth_repository_impl.dart';
import 'package:dhulia/features/auth/data/user_repository_impl.dart';
import 'package:dhulia/features/auth/presentation/auth_controller.dart'
    show authRepositoryProvider, userRepositoryProvider;
import 'package:dhulia/features/artists/data/artist_repository_impl.dart';
import 'package:dhulia/features/artists/data/photo_repository_impl.dart';
import 'package:dhulia/features/artists/domain/artist_repository.dart';
import 'package:dhulia/features/artists/domain/photo_repository.dart';
import 'package:dhulia/features/booking/data/booking_repository_impl.dart';
import 'package:dhulia/features/booking/domain/booking_repository.dart';
import 'package:dhulia/features/home/data/remote_config_setup.dart';
import 'package:dhulia/features/reviews/data/review_repository_impl.dart';
import 'package:dhulia/features/reviews/domain/review_repository.dart';
import 'package:dhulia/features/favourites/data/firestore_favourite_repository.dart';
import 'package:dhulia/features/favourites/domain/favourite_repository.dart';
import 'package:dhulia/l10n/app_localizations.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final crashlyticsReporterProvider = Provider<CrashlyticsReporter>((ref) {
  return const FirebaseCrashlyticsReporter();
});

final artistRepositoryProvider = Provider<ArtistRepository>((ref) {
  return FirestoreArtistRepository(
    firestore: FirebaseFirestore.instance,
    reporter: ref.watch(crashlyticsReporterProvider),
  );
});

final photoRepositoryProvider = Provider<PhotoRepository>((ref) {
  return FirestorePhotoRepository(firestore: FirebaseFirestore.instance);
});

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return FirestoreBookingRepository(
    firestore: FirebaseFirestore.instance,
    reporter: ref.watch(crashlyticsReporterProvider),
  );
});

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return FirestoreReviewRepository(firestore: FirebaseFirestore.instance);
});

final favouriteRepositoryProvider = Provider<FavouriteRepository>((ref) {
  return FirestoreFavouriteRepository(firestore: FirebaseFirestore.instance);
});

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await configureFirestore();
    await configureRemoteConfig();
    if (kDebugMode) {
      await FirebaseAppCheck.instance.activate(
        androidProvider: AndroidProvider.debug,
      );
    } else {
      await FirebaseAppCheck.instance.activate(
        androidProvider: AndroidProvider.playIntegrity,
      );
    }
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  } catch (e, stack) {
    debugPrint('Initialization error: $e\n$stack');
  }

  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        connectivityServiceProvider.overrideWith((ref) => ConnectivityService(
          connectivity: Connectivity(),
          firestore: FirebaseFirestore.instance,
        )),
        authRepositoryProvider.overrideWith((ref) => FirebaseAuthRepository(
          auth: FirebaseAuth.instance,
          googleSignIn: GoogleSignIn(),
        )),
        userRepositoryProvider.overrideWith((ref) => FirestoreUserRepository(
          firestore: FirebaseFirestore.instance,
        )),
      ],
      child: const DhuliaApp(),
    ),
  );
}

class DhuliaApp extends ConsumerWidget {
  const DhuliaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final localeState = ref.watch(localeControllerProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      theme: AppTheme.light,
      locale: localeState.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return OfflineBanner(child: child!);
      },
    );
  }
}
