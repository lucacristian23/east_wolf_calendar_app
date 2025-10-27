
import 'package:east_wolf_calendar_app/pages/all_future_days_page.dart';
import 'package:east_wolf_calendar_app/pages/all_past_days_page.dart';
import 'package:east_wolf_calendar_app/pages/calendar_page.dart';
import 'package:east_wolf_calendar_app/pages/login_page.dart';
import 'package:east_wolf_calendar_app/pages/profile_page.dart';
import 'package:go_router/go_router.dart';

final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) =>  LoginPage()),
    GoRoute(path: '/calendarPage', builder: (context, state) => const CalendarPage()),
    GoRoute(path: '/profilePage', builder: (context, state) => const ProfilePage()),
     GoRoute(path: '/allFutureDaysPage', builder: (context, state) => const AllFutureDaysPage()),
      GoRoute(path: '/allPastDaysPage', builder: (context, state) => const AllPastDaysPage()),
  ],
);