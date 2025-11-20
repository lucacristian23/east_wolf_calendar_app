import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:east_wolf_calendar_app/presentation/presentation.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';

GoRouter appRouter(BuildContext context) {
  final loginCubit = context.read<LoginCubit>();

  return GoRouter(
    debugLogDiagnostics: kDebugMode,
    refreshListenable: GoRouterRefreshStream(FirebaseAuth.instance.authStateChanges()),
    initialLocation: '/',
    redirect: (context, state) {
      final user = loginCubit.state.user;
      final loggingIn = state.uri.toString() == '/';

      if (user == null) {
        // Not logged in → always go to login
        return loggingIn ? null : '/';
      } else {
        // Logged in → prevent showing login page
        if (loggingIn) {
          // Optional: check if admin
          // You can fetch role from Firestore here or from your cubit
          return '/calendar';
        }
        return null;
      }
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
        builder: (context, state) => const RegistrationPage(),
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