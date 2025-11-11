
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:east_wolf_calendar_app/app/app.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:east_wolf_calendar_app/components.dart/components.dart';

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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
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

  /// Calculates total days from both future and past holidays
  int getTotalDays(BuildContext context) {
    final futureHolidays = context.read<DataCubit>().state;
    final pastHolidays = context.read<PastDataCubit>().state;

    int sumDays(List<Holiday> holidays) =>
        holidays.fold(0, (sum, h) => sum + h.endDate.difference(h.startDate).inDays + 1);

    return sumDays(futureHolidays) + sumDays(pastHolidays);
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
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ✅ Reactive StatBubbles: rebuild on any cubit update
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
                                    HolidaysBox(
                                      title: 'Future Days Off',
                                      data: futureHolidays,
                                      routeName: allFutureDaysRouteName,
                                      backgroundColorCard:
                                          const Color.fromARGB(255, 211, 242, 218),
                                    ),
                                    const SizedBox(height: 20),
                                    if (pastHolidays.isEmpty)
                                      const Center(
                                        child: Text('No past holidays booked.'),
                                      )
                                    else
                                      HolidaysBox(
                                        title: 'Past Days Off',
                                        data: pastHolidays,
                                        routeName: allPastDaysRouteName,
                                        backgroundColorCard:
                                            const Color.fromARGB(255, 243, 220, 227),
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




// import 'package:appwrite/appwrite.dart';
// import 'package:appwrite/models.dart' as models;
// import 'package:east_wolf_calendar_app/app/app.dart';
// import 'package:east_wolf_calendar_app/bloc/bloc.dart';
// import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:east_wolf_calendar_app/components.dart/components.dart';

// class ProfilePage extends StatefulWidget {
//   final Account account;
//   const ProfilePage({super.key, required this.account});

//   @override
//   State<ProfilePage> createState() => _ProfilePageState();
// }

// class _ProfilePageState extends State<ProfilePage> {
//   models.User? loggedInUser;

//   @override
//   void initState() {
//     super.initState();
//     final user = context.read<LoginCubit>().state.userData as models.User?;
//     if (user != null) {
//       loggedInUser = user;
//     }
//   }

//   Future<void> _confirmLogout(BuildContext context) async {
//     final shouldLogout = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Confirm Logout'),
//         content: const Text('Are you sure you want to log out?'),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             onPressed: () => Navigator.pop(context, true),
//             child: const Text('Yes, log out'),
//           ),
//         ],
//       ),
//     );

//     if (shouldLogout == true) {
//       await _logout(context);
//     }
//   }

//   Future<void> _logout(BuildContext context) async {
//     try {
//       await widget.account.deleteSession(sessionId: 'current');
//       context.read<LoginCubit>().logout();
//       if (mounted) context.goNamed('login');
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Logout failed: $e')),
//         );
//       }
//     }
//   }

//   /// Calculates total days from both future and past holidays
//   int getTotalDays(BuildContext context) {
//     final futureHolidays = context.read<DataCubit>().state;
//     final pastHolidays = context.read<PastDataCubit>().state;

//     int sumDays(List<Holiday> holidays) =>
//         holidays.fold(0, (sum, h) => sum + h.endDate.difference(h.startDate).inDays + 1);

//     return sumDays(futureHolidays) + sumDays(pastHolidays);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_new),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: const Text(
//           "Profile",
//           style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.logout),
//             tooltip: 'Logout',
//             onPressed: () => _confirmLogout(context),
//           ),
//         ],
//       ),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
//         child: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 'Email',
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 4),
//               BlocBuilder<LoginCubit, LoginState>(
//                 builder: (context, state) {
//                   final user = state.userData as models.User?;
//                   return Text(
//                     user?.email ?? 'No email set',
//                     style: const TextStyle(fontSize: 14, color: Colors.black87),
//                   );
//                 },
//               ),
//               const SizedBox(height: 30),
//               loggedInUser == null
//                   ? const Center(child: Text('No user logged in.'))
//                   : Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // ✅ Reactive StatBubbles: rebuild on any cubit update
//                         BlocBuilder<DataCubit, List<Holiday>>(
//                           builder: (context, futureHolidays) {
//                             return BlocBuilder<PastDataCubit, List<Holiday>>(
//                               builder: (context, pastHolidays) {
//                                 final daysTook = getTotalDays(context);
//                                 final daysLeft = 21 - daysTook;

//                                 return Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Row(
//                                       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                                       children: [
//                                         StatBubble(
//                                           color: Colors.red,
//                                           number: daysTook,
//                                           label: 'Days Took',
//                                         ),
//                                         StatBubble(
//                                           color: Colors.blue,
//                                           number: daysLeft,
//                                           label: 'Days Left',
//                                         ),
//                                       ],
//                                     ),
//                                     const SizedBox(height: 20),
//                                     HolidaysBox(
//                                       title: 'Future Days Off',
//                                       data: futureHolidays,
//                                       routeName: allFutureDaysRouteName,
//                                       backgroundColorCard:
//                                           const Color.fromARGB(255, 211, 242, 218),
//                                     ),
//                                     const SizedBox(height: 20),
//                                     if (pastHolidays.isEmpty)
//                                       const Center(
//                                         child: Text('No past holidays booked.'),
//                                       )
//                                     else
//                                       HolidaysBox(
//                                         title: 'Past Days Off',
//                                         data: pastHolidays,
//                                         routeName: allPastDaysRouteName,
//                                         backgroundColorCard:
//                                             const Color.fromARGB(255, 243, 220, 227),
//                                       ),
//                                   ],
//                                 );
//                               },
//                             );
//                           },
//                         ),
//                       ],
//                     ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }