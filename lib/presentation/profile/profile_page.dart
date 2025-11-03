
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:appwrite/models.dart' as models;
import 'package:east_wolf_calendar_app/app/config/environment.dart';
import 'package:east_wolf_calendar_app/app/routing/routes.dart';
import 'package:east_wolf_calendar_app/app/routing/routing.dart';
import 'package:east_wolf_calendar_app/components.dart/holidays_box.dart';
import 'package:east_wolf_calendar_app/components.dart/stat_bubble.dart';
import 'package:east_wolf_calendar_app/bloc/data_cubit/data_cubit.dart';
import 'package:east_wolf_calendar_app/bloc/login_cubit/login_cubit.dart';
import 'package:east_wolf_calendar_app/bloc/past_data_cubit/past_data_cubit.dart';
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
  Future<List<Holiday>>? _holidaysFuture;

  models.User? loggedInUser;

  @override
  void initState() {
    super.initState();
    final user = context.read<LoginCubit>().state.userData as models.User?;
    if (user != null) {
      loggedInUser = user;
      _holidaysFuture = getUserHolidays(user.$id);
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

  int getTotalDays(List<Holiday> list) {
    return list.fold(
      0,
      (sum, h) => sum + h.endDate.difference(h.startDate).inDays + 1,
    );
  }

  Future<List<Holiday>> getUserHolidays(String userId) async {
    try {
      final databases = Databases(widget.account.client);
      final result = await databases.listDocuments(
        databaseId: Environment.databaseId,
        collectionId: Environment.collectionId,
        queries: [Query.equal('userId', userId)],
      );

      return result.documents.map((doc) {
        return Holiday(
          startDate: DateTime.parse(doc.data['startDate']),
          endDate: DateTime.parse(doc.data['endDate']),
          reason: doc.data['reason'],
          id: doc.$id,
        );
      }).toList();
    } catch (e) {
      debugPrint('Error fetching holidays: $e');
      return [];
    }
  }

  /// Refresh the Future after deleting a holiday
  Future<void> _refreshHolidays() async {
    if (loggedInUser != null) {
      setState(() {
        _holidaysFuture = getUserHolidays(loggedInUser!.$id);
      });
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
          onPressed: () => _logout(context),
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
            _holidaysFuture == null
                ? const Center(child: Text('No user logged in.'))
                : FutureBuilder<List<Holiday>>(
                    future: _holidaysFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        return Text('Error loading holidays: ${snapshot.error}');
                      } 

// else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//                         return const Text('No holidays found.');
//                       }




                      final holidays = snapshot.data!;
                      print(holidays);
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
                          const SizedBox(height: 20),
                          BlocBuilder<PastDataCubit, List<Holiday>>(
                            builder: (context, pastHolidays) {
                              return HolidaysBox(
                                title: 'Past Days Off',
                                data: pastHolidays,
                                routeName: allPastDaysRouteName,
                                backgroundColorCard: Colors.red,
                                onHolidayDeleted: null, // optional, as past data is read-only
                              );
                            },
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
