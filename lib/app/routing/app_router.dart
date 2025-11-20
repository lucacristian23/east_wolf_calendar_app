import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:east_wolf_calendar_app/presentation/presentation.dart';


GoRouter appRouter(BuildContext context) {
  return GoRouter(
    debugLogDiagnostics: kDebugMode,
    // Re-evaluates redirect logic whenever Auth state changes
    refreshListenable: GoRouterRefreshStream(FirebaseAuth.instance.authStateChanges()),
    initialLocation: '/',
    redirect: (context, state) {
      final user = FirebaseAuth.instance.currentUser;
      final isLoggedIn = user != null;
      
      // Check if email is verified (default to false if user is null)
      final isVerified = user?.emailVerified ?? false;

      // Check current location
      final isLoggingIn = state.matchedLocation == '/';
      final isRegistering = state.matchedLocation == '/registration';
      final isPublicRoute = isLoggingIn || isRegistering;

      // 1. User is NOT Logged In
      if (!isLoggedIn) {
        // If trying to access Login or Register, allow it.
        if (isPublicRoute) return null;
        
        // If trying to access a private route (e.g. Calendar), redirect to Login.
        return '/';
      }

      // 2. User IS Logged In, but NOT Verified
      if (!isVerified) {
        // If they are on a public route (Login/Register), let them stay there.
        // This allows them to see the "Check your inbox" dialog or sign out.
        if (isPublicRoute) return null;

        // If they try to force access to a private route, kick them back to Login.
        return '/';
      }

      // 3. User IS Logged In AND Verified
      // If they are on Login/Register, redirect them to the Calendar (Home).
      if (isPublicRoute) {
        return '/calendar';
      }

      // Allow access to private routes
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'login',
        builder: (context, state) {
           // Assuming you pass Account/Client via providers now, or update LoginPage to not require them if using Firebase entirely.
           // Based on previous context, LoginPage might still expect 'account'. 
           // If you migrated fully to Firebase, you should update LoginPage constructor.
           // For now, keeping it const as per your snippet.
           return const LoginPage(); 
        },
      ),
      GoRoute(
        path: '/admin',
        name: 'adminDashboard',
        builder: (context, state) => const AdminDashboardPage(),
      ),
      GoRoute(
        path: '/calendar',
        name: 'calendar',
        builder: (context, state) => const CalendarPage(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: '/allFutureDays',
        name: 'allFutureDays',
        builder: (context, state) => const AllFutureDaysPage(),
      ),
      GoRoute(
        path: '/allPastDays',
        name: 'allPastDays',
        builder: (context, state) => const AllPastDaysPage(),
      ),
      GoRoute(
        path: '/registration',
        name: 'registration',
        builder: (context, state) => const RegisterPage(),
      ),
    ],
  );
}

/// Utility class to convert Stream into a Listenable for GoRouter refresh
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<User?> stream) {
    notifyListeners();
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<User?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}