import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/app/routing/routes.dart';
import 'package:east_wolf_calendar_app/presentation/admin%20root%20page/admin_root_page.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/bottom%20nav%20bar/bottomnavbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:east_wolf_calendar_app/presentation/presentation.dart';





GoRouter appRouter(BuildContext context) {
  
  // Helper for custom fade transitions
  Page<dynamic> buildFadeTransition(BuildContext context, GoRouterState state, Widget child) {
    return CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 200),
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
      final isRegistering = state.matchedLocation == registrationRoutePath;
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
      // ⚠️ Optimization Tip: In production, consider fetching this once via a Provider/Cubit
      final userDoc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();

      final userData = userDoc.data();
      final role = userData?['role'] ?? "user";
      final bool profileCompleted = userData?['profileCompleted'] ?? false;

      // 4. Check if the User is Admin
      if (role == "admin") {
        // If already at admin root (or sub-routes if you add them later), stay there
        if (state.matchedLocation.startsWith(adminRoutePath)) return null;
        return adminRoutePath;
      }

      // 5. Check Profile Completion (For standard users)
      final isOnCompletionPage = state.matchedLocation == profileCompletationPath;

      if (!profileCompleted) {
        if (isOnCompletionPage) return null;
        return profileCompletationPath;
      }

      if (isOnCompletionPage && profileCompleted) {
        return calendarRoutePath;
      }

      // 6. Default User Redirection from login
      if (isPublicRoute) {
        return calendarRoutePath;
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
        path: registrationRoutePath,
        name: registrationRouteName,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: profileCompletationPath,
        name: profileCompletationName,
        builder: (context, state) => const ProfileCompletationPage(),
      ),

      // --- ADMIN ROUTE (Has its own internal Bottom Nav via AdminRootPage) ---
      GoRoute(
        path: adminRoutePath,
        name: adminRouteName,
        builder: (context, state) => const AdminRootPage(), 
      ),

      // --- SECONDARY PAGES (Cover Bottom Nav) ---
      GoRoute(
        path: allFutureDaysRoutePath,
        name: allFutureDaysRouteName,
        builder: (context, state) => const AllFutureDaysPage(),
      ),
      GoRoute(
        path: allPastDaysRoutePath,
        name: allPastDaysRouteName,
        builder: (context, state) => const AllPastDaysPage(),
      ),

      // --- USER SHELL ROUTE (Holds the User Bottom Nav) ---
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
                path: calendarRoutePath,
                name: calendarRouteName,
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
                path: officePresencePath,
                name: officePresenceName,
                pageBuilder: (context, state) => buildFadeTransition(
                  context, 
                  state, 
                  // ⭐️ Standard User (isAdmin = false by default)
                  const OfficePresencePage() 
                ),
              ),
            ],
          ),

          // BRANCH 3: Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: profileRoutePath,
                name: profileRouteName,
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
// WRAPPER: Connects Shell to User BottomNavBar
// ---------------------------------------------------------
class MainAppWrapper extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainAppWrapper({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Use extendBody so content flows behind the floating nav bar
      extendBody: true, 
      body: Stack(
        children: [
          // LAYER 1: The Page Content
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
              // ⭐️ User-Specific Navigation Items
              items: const [
                NavBarItemData(icon: Icons.calendar_today_rounded, label: 'Calendar'),
                NavBarItemData(icon: Icons.business_rounded, label: 'Office'),
                NavBarItemData(icon: Icons.person_rounded, label: 'Profile'),
              ],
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