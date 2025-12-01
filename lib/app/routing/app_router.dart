import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:east_wolf_calendar_app/presentation/presentation.dart';

GoRouter appRouter(BuildContext context) {
  return GoRouter(
    debugLogDiagnostics: kDebugMode,
    // Re-evaluates redirect logic whenever Auth state changes
    refreshListenable: GoRouterRefreshStream(
      FirebaseAuth.instance.authStateChanges(),
    ),
    initialLocation: '/',
    redirect: (context, state) async {
      final user = FirebaseAuth.instance.currentUser;
      final isLoggedIn = user != null;

      // Check current location variables
      final isLoggingIn = state.matchedLocation == '/';
      final isRegistering = state.matchedLocation == '/registration';
      final isPublicRoute = isLoggingIn || isRegistering;

      // ------------------------------------------------------
      // 1. User is NOT Logged In
      // ------------------------------------------------------
      if (!isLoggedIn) {
        if (isPublicRoute) return null;
        return '/';
      }

      // ------------------------------------------------------
      // 2. User IS Logged In, but Email NOT Verified
      // ------------------------------------------------------
      final isVerified = user.emailVerified;
      if (!isVerified) {
        if (isPublicRoute) return null;
        return '/';
      }

      // ------------------------------------------------------
      // 3. Fetch User Data (Role & Profile Completion)
      // ------------------------------------------------------
      // We fetch this here to determine where they are allowed to go
      final userDoc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();

      // Safely access data
      final userData = userDoc.data();
      final role = userData?['role'] ?? "user";
      
      // Check the boolean field from your screenshot
      final bool profileCompleted = userData?['profileCompleted'] ?? false;

      // ------------------------------------------------------
      // 4. Check Profile Completion Status
      // ------------------------------------------------------
      final isOnCompletionPage = state.matchedLocation == '/profileCompletation';

      if (!profileCompleted) {
        // If profile is NOT completed, force them to the completion page.
        // If they are already there, allow it (return null).
        if (isOnCompletionPage) return null;
        
        return '/profileCompletation';
      }

      // If profile IS completed, prevent them from accessing the completion page again.
      if (isOnCompletionPage) {
        // Redirect to their dashboard if they try to go back to completion page
        return role == "admin" ? '/admin' : '/calendar';
      }

      // ------------------------------------------------------
      // 5. Role Based Redirection
      // ------------------------------------------------------
      if (role == "admin") {
        // If user is admin, send to admin dashboard.
        // We check matchedLocation to prevent an infinite redirect loop.
        if (state.matchedLocation == '/admin') return null;
        return '/admin';
      }

      // ------------------------------------------------------
      // 6. Default User Redirection (Calendar)
      // ------------------------------------------------------
      // If they are on a public route (Login/Register), send to Calendar.
      if (isPublicRoute) {
        return '/calendar';
      }

      // Allow access to other private routes (Profile, etc.)
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'login',
        builder: (context, state) => const LoginPage(),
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
      // Ensure you have created this page widget
      GoRoute(
        path: '/profileCompletation',
        name: 'profileCompletation',
        builder: (context, state) => const ProfileCompletationPage(),
      ),
       GoRoute(
        path: '/officePresence',
        name: 'officePresence',
        builder: (context, state) => const ProfileCompletationPage(),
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