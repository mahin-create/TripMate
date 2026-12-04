import 'package:go_router/go_router.dart';
import 'package:tripmate/features/explore/presentation/screens/explore_screen.dart';
import 'package:tripmate/features/travel_inspiration/presentation/screens/travel_inspiration_page.dart';
import 'package:tripmate/features/trips/data/models/trip_model.dart';
import 'package:tripmate/features/trips/domain/entities/trip_draft.dart';
import 'package:tripmate/features/trips/presentation/screens/create_trip_screen.dart';
import 'package:tripmate/features/trips/presentation/screens/edit_trip_screen.dart';
import 'package:tripmate/features/trips/presentation/screens/itinerary_screen.dart';
import 'package:tripmate/features/trips/presentation/screens/my_trips_screen.dart';
import 'package:tripmate/features/trips/presentation/screens/saved_itinerary_screen.dart.dart';
import 'package:tripmate/features/trips/presentation/screens/update_itinerary_preview_screen.dart';

import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/auth_gate.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/profile_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(path: '/auth', builder: (context, state) => const AuthGate()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/profile',
        builder: (context, state) =>
            ProfileScreen(showBottomNavigationBar: state.extra == true),
      ),
      GoRoute(
        path: '/create-trip',
        builder: (context, state) {
          final destination = state.extra;

          return CreateTripScreen(
            initialDestination: destination is String ? destination : null,
          );
        },
      ),
      GoRoute(
        path: '/my-trips',
        builder: (context, state) =>
            MyTripsScreen(showBottomNavigationBar: state.extra == true),
      ),
      GoRoute(
        path: '/edit-trip',
        builder: (context, state) {
          final trip = state.extra as TripModel;

          return EditTripScreen(trip: trip);
        },
      ),
      GoRoute(
        path: '/itinerary',
        builder: (context, state) {
          final tripDraft = state.extra as TripDraft;

          return ItineraryScreen(tripDraft: tripDraft);
        },
      ),
      GoRoute(
        path: '/saved-itinerary',
        builder: (context, state) {
          final trip = state.extra as TripModel;

          return SavedItineraryScreen(trip: trip);
        },
      ),
      GoRoute(
        path: '/update-itinerary-preview',
        builder: (context, state) {
          final trip = state.extra as TripModel;

          return UpdateItineraryPreviewScreen(updatedTrip: trip);
        },
      ),
      GoRoute(
        path: '/travel-inspiration',
        builder: (context, state) => const TravelInspirationPage(),
      ),
      GoRoute(
        path: '/explore-screen',
        builder: (context, state) =>
            ExploreScreen(showBottomNavigationBar: state.extra == true),
      ),
    ],
  );
}
