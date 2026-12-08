import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:dhulia/core/routing/locale_controller.dart';
import 'package:dhulia/features/auth/domain/user_model.dart';
import 'package:dhulia/features/auth/presentation/auth_controller.dart';
import 'package:dhulia/features/auth/presentation/language_picker_screen.dart';
import 'package:dhulia/features/auth/presentation/phone_entry_screen.dart';
import 'package:dhulia/features/auth/presentation/role_selection_screen.dart';
import 'package:dhulia/features/auth/presentation/sign_in_screen.dart';
import 'package:dhulia/features/auth/presentation/settings_screen.dart';
import 'package:dhulia/features/auth/presentation/splash_screen.dart';
import 'package:dhulia/features/artists/presentation/artist_availability_calendar.dart';
import 'package:dhulia/features/artists/presentation/artist_detail_screen.dart';
import 'package:dhulia/features/artists/presentation/customer_home_screen.dart';
import 'package:dhulia/features/artists/presentation/artist_profile_editor_screen.dart';
import 'package:dhulia/features/artists/presentation/photo_grid_editor_demo.dart';
import 'package:dhulia/features/artists/presentation/saved_artists_screen.dart';
import 'package:dhulia/features/booking/presentation/artist_requests_screen.dart';
import 'package:dhulia/features/booking/presentation/booking_request_screen.dart';
import 'package:dhulia/features/booking/presentation/my_bookings_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String language = '/language';
  static const String signIn = '/sign-in';
  static const String roleSelection = '/role-selection';
  static const String phoneEntry = '/phone-entry';
  static const String home = '/home';
  static const String saved = '/saved';
  static const String settings = '/settings';
  static const String artistDetail = '/artist/:id';
  static const String artistProfileEditor = '/artist/profile';
  static const String artistAvailability = '/artist/availability';
  static const String bookingRequest = '/booking/request/:artistId';
  static const String myBookings = '/bookings/my';
  static const String artistRequests = '/bookings/requests';
  static const String photoEditorDemo = '/demo/photo-editor';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  GoRouter? router;
  router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.language,
        builder: (context, state) => const LanguagePickerScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.roleSelection,
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.phoneEntry,
        builder: (context, state) => const PhoneEntryScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const CustomerHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.saved,
        builder: (context, state) => const SavedArtistsScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.artistProfileEditor,
        builder: (context, state) => const ArtistProfileEditorScreen(),
      ),
      GoRoute(
        path: AppRoutes.artistAvailability,
        builder: (context, state) {
          final user = ref.read(authControllerProvider).user;
          String? currentUid;
          try {
            currentUid = FirebaseAuth.instance.currentUser?.uid;
          } catch (_) {}
          final artistId = state.pathParameters['id'] ?? currentUid ?? user?.uid ?? 'current_user_id';
          return ArtistAvailabilityCalendar(artistId: artistId);
        },
      ),
      GoRoute(
        path: AppRoutes.artistDetail,
        builder: (context, state) => ArtistDetailScreen(artistId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.bookingRequest,
        builder: (context, state) {
          final artistId = state.pathParameters['artistId']!;
          return BookingRequestScreen(artistId: artistId);
        },
      ),
      GoRoute(
        path: AppRoutes.myBookings,
        builder: (context, state) => const MyBookingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.artistRequests,
        builder: (context, state) => const ArtistRequestsScreen(),
      ),
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.photoEditorDemo,
          builder: (context, state) => const PhotoGridEditorDemoScreen(),
        ),
    ],
    redirect: (context, state) {
      final location = state.matchedLocation;
      final localeState = ref.read(localeControllerProvider);
      final auth = ref.read(authControllerProvider);

      if (auth.isLoading) {
        return null;
      }
      if (location == AppRoutes.splash) {
        if (localeState.hasChosenLanguage) {
          return AppRoutes.home;
        }
        return AppRoutes.language;
      }
      if (!localeState.hasChosenLanguage && location == AppRoutes.home) {
        return AppRoutes.language;
      }
      if (localeState.hasChosenLanguage && location == AppRoutes.language) {
        return AppRoutes.home;
      }
      if (!auth.isSignedIn) {
        if (location != AppRoutes.signIn) {
          return AppRoutes.signIn;
        }
        return null;
      }
      if (!auth.hasRole) {
        if (location != AppRoutes.roleSelection && location != AppRoutes.phoneEntry) {
          return AppRoutes.roleSelection;
        }
        return null;
      }

      final isCustomer = auth.user?.role == UserRole.customer;
      final isArtist = auth.user?.role == UserRole.artist;

      final artistRoutes = <String>{
        AppRoutes.artistRequests,
        AppRoutes.artistAvailability,
        AppRoutes.artistProfileEditor,
      };

      final customerRoutes = <String>{
        AppRoutes.home,
        AppRoutes.saved,
        AppRoutes.myBookings,
      };

      if (isCustomer && artistRoutes.contains(location)) {
        return AppRoutes.home;
      }

      if (isArtist && customerRoutes.contains(location)) {
        return AppRoutes.artistRequests;
      }

      // Signed in with a role: onboarding goes to Home or Requests.
      final onboarding = <String>{
        AppRoutes.signIn,
        AppRoutes.roleSelection,
        AppRoutes.phoneEntry,
      };
      if (onboarding.contains(location)) {
        if (isArtist) {
          return AppRoutes.artistRequests;
        }
        return AppRoutes.home;
      }
      return null;
    },
  );

  ref.listen(localeControllerProvider, (_, __) {
    router?.refresh();
  });
  ref.listen(authControllerProvider, (_, __) {
    router?.refresh();
  });

  return router!;
});
