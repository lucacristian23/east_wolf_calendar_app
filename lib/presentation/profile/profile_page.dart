
import 'package:east_wolf_calendar_app/app/app.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils.dart/snackbar_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:east_wolf_calendar_app/components.dart/components.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  User? loggedInUser;

  @override
  void initState() {
    super.initState();
    final user = context.read<LoginCubit>().state.user;
    if (user != null) {
      loggedInUser = user;
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes, log out'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await _logout(context);
    }
  }

  Future<void> _logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      context.read<LoginCubit>().logout();
      if (mounted) context.goNamed('login');
      if (mounted) showInstantSnackBar(context, 'Logged out successfully.');
    } catch (e) {
      if (mounted) {
        showInstantSnackBar(context, 'Logout failed: $e');
      }
    }
  }

  int getTotalDays(BuildContext context) {
    final futureHolidays = context.read<DataCubit>().state;
    final pastHolidays = context.read<PastDataCubit>().state;

    int sumDays(List<Holiday> holidays) => holidays.fold(
        0, (sum, h) => sum + h.endDate.difference(h.startDate).inDays + 1);

    return sumDays(futureHolidays) + sumDays(pastHolidays);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    // ⭐️ UNIFIED PURPLE THEME COLORS
    final boxBackgroundColor = isDarkMode 
        ? const Color(0xFF2A1635) // Deep rich plum for Dark Mode
        : const Color(0xFFF3E5F5); // Soft Lavender for Light Mode

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Profile",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: isDarkMode
                  ? const Icon(
                      Icons.light_mode_outlined,
                      key: ValueKey('moonIcon'),
                    )
                  : const Icon(key: ValueKey('sun'), Icons.dark_mode_outlined),
            ),
            onPressed: () {
              context.read<ThemeCubit>().toggleTheme();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Email',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              BlocBuilder<LoginCubit, LoginState>(
                builder: (context, state) {
                  final user = state.user as User?;
                  return Text(
                    user?.email ?? 'No email set',
                    style: const TextStyle(fontSize: 14),
                  );
                },
              ),
              const SizedBox(height: 30),
              loggedInUser == null
                  ? const Center(child: Text('No user logged in.'))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BlocBuilder<DataCubit, List<Holiday>>(
                          builder: (context, futureHolidays) {
                            return BlocBuilder<PastDataCubit, List<Holiday>>(
                              builder: (context, pastHolidays) {
                                final daysTook = getTotalDays(context);
                                final daysLeft = 21 - daysTook;

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: [
                                        StatBubble(
                                          color: Colors.red,
                                          number: daysTook,
                                          label: 'Days Took',
                                        ),
                                        StatBubble(
                                          color: Colors.blue,
                                          number: daysLeft,
                                          label: 'Days Left',
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    
                                    // ⭐️ FUTURE HOLIDAYS BOX
                                    HolidaysBox(
                                      title: 'Future Days Off',
                                      data: futureHolidays,
                                      routeName: allFutureDaysRouteName,
                                      backgroundColorCard: boxBackgroundColor,
                                    ),
                                    
                                    const SizedBox(height: 20),
                                    
                                    if (pastHolidays.isEmpty)
                                      Center(
                                        child: Text(
                                          'No past holidays booked.',
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                      )
                                    else
                                      // ⭐️ PAST HOLIDAYS BOX
                                      HolidaysBox(
                                        title: 'Past Days Off',
                                        data: pastHolidays,
                                        routeName: allPastDaysRouteName,
                                        backgroundColorCard: boxBackgroundColor,
                                      ),
                                  ],
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }
}