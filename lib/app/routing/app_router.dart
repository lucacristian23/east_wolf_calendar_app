import 'package:appwrite/appwrite.dart';
import 'package:east_wolf_calendar_app/app/routing/routes.dart';
import 'package:east_wolf_calendar_app/presentation/presentation.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

// Inițializează clientul Appwrite
final Client client = Client()
  ..setEndpoint('https://fra.cloud.appwrite.io/v1')
  ..setProject('6900c257003507eea0ab');

// Creează Account
final Account account = Account(client);

final GoRouter router = GoRouter(
  debugLogDiagnostics: kDebugMode,
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'login',
      builder: (context, state) => LoginPage(account: account), // <--- trimite account
    ),
    GoRoute(
  path: '/admin',
  name: 'adminDashboard',
  builder: (context, state) => AdminDashboardPage(account: account),
),
    GoRoute(
      path: calendarRoutePath,
      name: calendarRouteName,
      builder: (context, state) => const CalendarPage(),
    ),
    GoRoute(
      path: profileRoutePath,
      name: profileRouteName,
      builder: (context, state) =>  ProfilePage(account: account),
    ),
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
    GoRoute(path: registrationRoutePath,
    name: registrationRouteName,
    builder: (context , state) => RegistrationPage(),
    )
  ],
);
