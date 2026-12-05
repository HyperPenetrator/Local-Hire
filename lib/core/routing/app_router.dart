import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:dhulia/core/routing/locale_controller.dart';
import 'package:dhulia/features/auth/presentation/language_picker_screen.dart';
import 'package:dhulia/features/auth/presentation/splash_screen.dart';
import 'package:dhulia/features/artists/presentation/artist_availability_calendar.dart';
import 'package:dhulia/features/artists/presentation/artist_detail_screen.dart';
import 'package:dhulia/features/artists/presentation/customer_home_screen.dart';
import 'package:dhulia/features/artists/presentation/artist_profile_editor_screen.dart';
import 'package:dhulia/features/artists/presentation/photo_grid_editor_demo.dart';
import 'package:dhulia/features/booking/presentation/artist_requests_screen.dart';
import 'package:dhulia/features/booking/presentation/booking_request_screen.dart';
import 'package:dhulia/features/booking/presentation/my_bookings_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String language = '/language';
  static const String home = '/home';
  static const String artistDetail = '/artist/:id';
  static const String artistProfileEditor = '/artist/profile';
  static const String artistAvailability = '/artist/availability';
  static const String bookingRequest = '/booking/request/:artistId';
  static const String myBookings = '/bookings/my';
  static const String artistRequests = '/bookings/requests';
  static const String photoEditorDemo = '/demo/photo-editor';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final localeState = ref.watch(localeControllerProvider);
  return GoRouter(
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
        path: AppRoutes.home,
        builder: (context, state) => const CustomerHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.artistDetail,
        builder: (context, state) => ArtistDetailScreen(artistId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.artistProfileEditor,
        builder: (context, state) => const ArtistProfileEditorScreen(),
      ),
      GoRoute(
        path: AppRoutes.artistAvailability,
        builder: (context, state) => ArtistAvailabilityCalendar(
          artistId: state.pathParameters['id']!,
        ),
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
      return null;
    },
  );
});
