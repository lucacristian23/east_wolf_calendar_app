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
    refreshListenable: GoRouterRefreshStream(
      FirebaseAuth.instance.authStateChanges(),
    ),
    initialLocation: '/',
    redirect: (context, state) async {
      final user = FirebaseAuth.instance.currentUser;
      final isLoggedIn = user != null;

      final isLoggingIn = state.matchedLocation == '/';
      final isRegistering = state.matchedLocation == '/registration';
      final isPublicRoute = isLoggingIn || isRegistering;

      // 1. User is NOT Logged In
      if (!isLoggedIn) {
        if (isPublicRoute) return null;
        return '/';
      }

      // 2. User IS Logged In, but Email NOT Verified
      final isVerified = user.emailVerified;
      if (!isVerified) {
        if (isPublicRoute) return null;
        return '/';
      }

      // 3. Fetch User Data
      final userDoc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();

      final userData = userDoc.data();
      final role = userData?['role'] ?? "user";
      final bool profileCompleted = userData?['profileCompleted'] ?? false;

      // ⭐️ 4. CHECK ROLE FIRST (Fix for Admins)
      // If user is admin, send them straight to dashboard.
      // They bypass the profile completion check.
      if (role == "admin") {
        if (state.matchedLocation == '/admin') return null;
        return '/admin';
      }

      // ⭐️ 5. Check Profile Completion (Only for regular users)
      final isOnCompletionPage = state.matchedLocation == '/profileCompletation';

      if (!profileCompleted) {
        // Force regular users to complete profile
        if (isOnCompletionPage) return null;
        return '/profileCompletation';
      }

      // If regular user tries to go back to completion page after finishing
      if (isOnCompletionPage && profileCompleted) {
        return '/calendar';
      }

      // 6. Default User Redirection (Calendar)
      if (isPublicRoute) {
        return '/calendar';
      }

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
      GoRoute(
        path: '/profileCompletation',
        name: 'profileCompletation',
        builder: (context, state) => const ProfileCompletationPage(),
      ),
       GoRoute(
        path: '/officePresence',
        name: 'officePresence',
        builder: (context, state) => const OfficePresencePage(),
      ),
    ],
  );
}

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