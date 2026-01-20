import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/bottom%20nav%20bar/bottomnavbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:east_wolf_calendar_app/presentation/presentation.dart';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // for kDebugMode
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';

// Import your pages here...
// import 'pages/login_page.dart';
// import 'widgets/bottom_nav_bar.dart'; 

GoRouter appRouter(BuildContext context) {
  // ⭐️ HELPER: The Polished Cross-Fade Transition
  Page<dynamic> buildFadeTransition(BuildContext context, GoRouterState state, Widget child) {
    return CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 200), // Snappy fade
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
          child: child,
        );
      },
    );
  }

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

      // 3. Fetch User Data (Note: In production, consider caching this in a provider/bloc)
      final userDoc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();

      final userData = userDoc.data();
      final role = userData?['role'] ?? "user";
      final bool profileCompleted = userData?['profileCompleted'] ?? false;

      // 4. Check if the User is Admin
      if (role == "admin") {
        if (state.matchedLocation == '/admin') return null;
        return '/admin';
      }

      // 5. Check Profile Completion
      final isOnCompletionPage = state.matchedLocation == '/profileCompletation';

      if (!profileCompleted) {
        if (isOnCompletionPage) return null;
        return '/profileCompletation';
      }

      if (isOnCompletionPage && profileCompleted) {
        return '/calendar';
      }

      // 6. Default User Redirection
      if (isPublicRoute) {
        return '/calendar';
      }

      return null;
    },
    routes: [
      // --- PUBLIC / STANDALONE ROUTES (No Bottom Nav) ---
      GoRoute(
        path: '/',
        name: 'login',
        builder: (context, state) => const LoginPage(),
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
        path: '/admin',
        name: 'adminDashboard',
        builder: (context, state) => const AdminDashboardPage(),
      ),
      // Secondary pages that should "cover" the bottom bar (Standard iOS behavior)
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

      // --- ⭐️ THE SHELL ROUTE (Holds the Bottom Nav) ---
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          // Pass the navigationShell to our wrapper widget
          return MainAppWrapper(navigationShell: navigationShell);
        },
        branches: [
          // BRANCH 1: Calendar
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/calendar',
                name: 'calendar',
                pageBuilder: (context, state) => buildFadeTransition(
                  context, 
                  state, 
                  const CalendarPage()
                ),
              ),
            ],
          ),

          // BRANCH 2: Office Presence
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/officePresence',
                name: 'officePresence',
                pageBuilder: (context, state) => buildFadeTransition(
                  context, 
                  state, 
                  const OfficePresencePage()
                ),
              ),
            ],
          ),

          // BRANCH 3: Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: 'profile',
                pageBuilder: (context, state) => buildFadeTransition(
                  context, 
                  state, 
                  const ProfilePage()
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

// ---------------------------------------------------------
// ⭐️ WRAPPER WIDGET
// This connects the StatefulNavigationShell to your Custom BottomNavBar
// ---------------------------------------------------------
class MainAppWrapper extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainAppWrapper({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ⭐️ CHANGED: We use a Stack instead of 'bottomNavigationBar'
      body: Stack(
        children: [
          // LAYER 1: The Page Content
          // This now extends to the very bottom of the screen!
          navigationShell,

          // LAYER 2: The Floating HUD
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: BottomNavBar(
              currentIndex: navigationShell.currentIndex,
              onTap: (index) {
                navigationShell.goBranch(
                  index,
                  initialLocation: index == navigationShell.currentIndex,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
// ---------------------------------------------------------
// REFRESH STREAM HELPER
// ---------------------------------------------------------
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