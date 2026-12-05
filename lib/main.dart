import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:dhulia/core/connectivity/connectivity_service.dart';
import 'package:dhulia/core/connectivity/offline_banner.dart';
import 'package:dhulia/core/routing/app_router.dart';
import 'package:dhulia/core/routing/locale_controller.dart';
import 'package:dhulia/core/theme/app_theme.dart';
import 'package:dhulia/features/artists/data/artist_repository_impl.dart';
import 'package:dhulia/features/artists/data/photo_repository_impl.dart';
import 'package:dhulia/features/artists/domain/artist_repository.dart';
import 'package:dhulia/features/artists/domain/photo_repository.dart';
import 'package:dhulia/features/booking/data/booking_repository_impl.dart';
import 'package:dhulia/features/booking/domain/booking_repository.dart';
import 'package:dhulia/l10n/app_localizations.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final artistRepositoryProvider = Provider<ArtistRepository>((ref) {
  return FirestoreArtistRepository(firestore: FirebaseFirestore.instance);
});

final photoRepositoryProvider = Provider<PhotoRepository>((ref) {
  return FirestorePhotoRepository(firestore: FirebaseFirestore.instance);
});

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return FirestoreBookingRepository(firestore: FirebaseFirestore.instance);
});

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        connectivityServiceProvider.overrideWith((ref) => ConnectivityService(
          connectivity: Connectivity(),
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
