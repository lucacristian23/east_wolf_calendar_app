import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/app/app.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:east_wolf_calendar_app/utils/functions/getTotalDays/get_total_days.dart';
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
      if (mounted)
        showInstantSnackBar(
          context,
          'Logged out successfully.',
          backgroundColor: Colors.purple,
        );
    } catch (e) {
      if (mounted) {
        showInstantSnackBar(
          context,
          'Logout failed: $e',
          backgroundColor: Colors.red,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    final boxBackgroundColor = isDarkMode
        ? const Color(0xFF2A1635)
        : const Color(0xFFF3E5F5);

    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "PROFILE",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        actions: [
          // ⭐️ Exact Theme Toggle from CalendarPage
         Padding(
  padding: const EdgeInsets.only(right: 16.0),
  child: Container(
    width: 32,
    height: 32,
    decoration: BoxDecoration(
      color: isDarkMode
          ? Colors.white.withOpacity(0.1)
          : Colors.grey.withOpacity(0.1),
      shape: BoxShape.circle,
    ),
    alignment: Alignment.center,
    child: IconButton(
      constraints: const BoxConstraints(),
      iconSize: 16,
      padding: EdgeInsets.zero,
      splashRadius: 18,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (child, animation) {
          return RotationTransition(
            turns: animation,
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: isDarkMode
            ? const Icon(
                Icons.light_mode_rounded,
                key: ValueKey('moonIcon'),
                color: Colors.yellow,
              )
            : const Icon(
                Icons.dark_mode_rounded,
                key: ValueKey('sun'),
                color: Colors.indigo,
              ),
      ),
      onPressed: () {
        context.read<ThemeCubit>().toggleTheme();
      },
    ),
  ),
),


         Padding(
  padding: const EdgeInsets.only(right: 8.0),
  child: Container(
    width: 32,
    height: 32,
    decoration: BoxDecoration(
      color: isDarkMode
          ? Colors.white.withOpacity(0.1)
          : Colors.grey.withOpacity(0.1),
      shape: BoxShape.circle,
    ),
    alignment: Alignment.center,
    child: IconButton(
      constraints: const BoxConstraints(),
      iconSize: 16,
      padding: EdgeInsets.zero,
      splashRadius: 18,
      icon: Icon(
        Icons.logout,
        color: isDarkMode ? Colors.redAccent : Colors.red,
      ),
      tooltip: 'Logout',
      onPressed: () => _confirmLogout(context),
    ),
  ),
),
          const SizedBox(width: 8),
        ],
      ),
      body: currentUser == null
          ? const Center(child: Text('No user logged in.'))
          : SingleChildScrollView(
              // ⭐️ Keep padding for floating Nav Bar
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // STREAM BUILDER FOR USER PROFILE DATA
                  StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(currentUser.uid)
                        .snapshots(),
                    builder: (context, snapshot) {
                      String firstName = "";
                      String lastName = "";
                      String? avatarUrl;

                      if (snapshot.hasData && snapshot.data!.exists) {
                        final data =
                            snapshot.data!.data() as Map<String, dynamic>;
                        firstName = data['firstName'] ?? "";
                        lastName = data['lastName'] ?? "";
                        avatarUrl = data['avatarUrl'];
                      }

                      return Column(
                        children: [
                          // Avatar Circle
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: theme.colorScheme.primary.withOpacity(
                                  0.5,
                                ),
                                width: 2,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: theme.colorScheme.primary
                                  .withOpacity(0.1),
                              backgroundImage: avatarUrl != null
                                  ? NetworkImage(avatarUrl)
                                  : null,
                              child: avatarUrl == null
                                  ? Icon(
                                      Icons.person,
                                      size: 50,
                                      color: theme.colorScheme.primary,
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Full Name
                          Text(
                            "$firstName $lastName".trim().isEmpty
                                ? "User"
                                : "$firstName $lastName",
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                            ),
                          ),

                          const SizedBox(height: 4),

                          // Email
                          Text(
                            currentUser.email ?? 'No email',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: isDarkMode
                                  ? Colors.white70
                                  : Colors.grey[700],
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 30),

                  // STATS & LISTS
                  Column(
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
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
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

                                  // FUTURE HOLIDAYS BOX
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
                                    // PAST HOLIDAYS BOX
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
    );
  }
}
