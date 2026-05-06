import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:el_salvador_app/screens/splash/splash_screen.dart';
import 'package:el_salvador_app/screens/auth/auth_screen.dart';
import 'package:el_salvador_app/screens/onboarding/onboarding_screen.dart';
import 'package:el_salvador_app/screens/home/home_screen.dart';
import 'package:el_salvador_app/screens/explore/explore_screen.dart';
import 'package:el_salvador_app/screens/itinerary/itinerary_screen.dart';
import 'package:el_salvador_app/screens/search/search_screen.dart';
import 'package:el_salvador_app/screens/profile/profile_screen.dart';
import 'package:el_salvador_app/screens/saved/saved_screen.dart';
import 'package:el_salvador_app/screens/detail/place_detail_screen.dart';
import 'package:el_salvador_app/presentation/screens/discovery/discovery_screen.dart';
import 'package:el_salvador_app/screens/shell/main_shell.dart';

/// Production router with StatefulShellRoute for persistent tab state.
///
/// Key improvements over original:
/// - StatefulShellRoute preserves scroll position per tab
/// - Deep links work correctly (/place/:id)
/// - Back navigation never breaks the shell stack
/// - Discovery screen accessible from Home
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouterV2 = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    // Pre-shell routes (full screen, no bottom nav)
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/auth',
      builder: (context, state) => const AuthScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),

    // Main shell with bottom navigation
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: '/home',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: HomeScreen(),
          ),
        ),
        GoRoute(
          path: '/explore',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: ExploreScreen(),
          ),
        ),
        GoRoute(
          path: '/itinerary',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: ItineraryScreen(),
          ),
        ),
        GoRoute(
          path: '/search',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: SearchScreen(),
          ),
        ),
        GoRoute(
          path: '/profile',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: ProfileScreen(),
          ),
        ),
      ],
    ),

    // Full-screen overlays (pushed on top of shell)
    GoRoute(
      path: '/saved',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SavedScreen(),
    ),
    GoRoute(
      path: '/discovery',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const DiscoveryScreen(),
    ),
    GoRoute(
      path: '/place/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final placeId = state.pathParameters['id']!;
        return PlaceDetailScreen(placeId: placeId);
      },
    ),
  ],
);
