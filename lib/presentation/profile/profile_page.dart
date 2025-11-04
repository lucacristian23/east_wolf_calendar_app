
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:east_wolf_calendar_app/app/config/environment.dart';
import 'package:east_wolf_calendar_app/app/routing/routes.dart';
import 'package:east_wolf_calendar_app/bloc/data_cubit/data_cubit.dart';
import 'package:east_wolf_calendar_app/components.dart/holidays_box.dart';
import 'package:east_wolf_calendar_app/components.dart/stat_bubble.dart';
import 'package:east_wolf_calendar_app/bloc/login_cubit/login_cubit.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ProfilePage extends StatefulWidget {
  final Account account;
  const ProfilePage({super.key, required this.account});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  models.User? loggedInUser;

  @override
  void initState() {
    super.initState();
    final user = context.read<LoginCubit>().state.userData as models.User?;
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false), // No
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
          ),
          onPressed: () => Navigator.pop(context, true), // Yes
          child: const Text('Yes, log out'),
        ),
      ],
    ),
  );

  // If user confirmed, proceed with logout
  if (shouldLogout == true) {
    await _logout(context);
  }
}

Future<void> _logout(BuildContext context) async {
  try {
    await widget.account.deleteSession(sessionId: 'current');
    context.read<LoginCubit>().logout();
    if (mounted) context.goNamed('login');
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }
}

  int getTotalDays(List<Holiday> holidays) {
    return holidays.fold(
      0,
      (sum, h) => sum + h.endDate.difference(h.startDate).inDays + 1,
    );
  }

  /// Refresh holidays if needed (e.g., after adding/deleting), updates cubit automatically
  Future<void> _refreshHolidays() async {
    final user = loggedInUser;
    if (user == null) return;

    try {
      final databases = Databases(widget.account.client);
      final result = await databases.listDocuments(
        databaseId: Environment.databaseId,
        collectionId: Environment.collectionId,
        queries: [Query.equal('userId', user.$id)],
      );

      final holidays = result.documents.map((doc) {
        return Holiday(
          startDate: DateTime.parse(doc.data['startDate']),
          endDate: DateTime.parse(doc.data['endDate']),
          reason: doc.data['reason'],
          id: doc.$id,
          isReviewed: doc.data['isReviewed'] ?? false,
          isApproved: doc.data['isApproved'] ?? false,
        );
      }).toList();

      context.read<DataCubit>().updateData(holidays);
    } catch (e) {
      debugPrint('Error refreshing holidays: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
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
              const Text(
                'Email',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              BlocBuilder<LoginCubit, LoginState>(
                builder: (context, state) {
                  final user = state.userData as models.User?;
                  return Text(
                    user?.email ?? 'No email set',
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  );
                },
              ),
              const SizedBox(height: 30),
              loggedInUser == null
                  ? const Center(child: Text('No user logged in.'))
                  : BlocBuilder<DataCubit, List<Holiday>>(
                      builder: (context, holidays) {
                        if (holidays.isEmpty) {
                          return const Center(
                            child: Text('No holidays booked yet.'),
                          );
                        }

                        final daysTook = getTotalDays(holidays);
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
                            HolidaysBox(
                              title: 'Future Days Off',
                              data: holidays,
                              routeName: allFutureDaysRouteName,
                              backgroundColorCard: Colors.blue,
                              onHolidayDeleted: _refreshHolidays,
                            ),
                          ],
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }
}