
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:east_wolf_calendar_app/app/config/environment.dart';
import 'package:east_wolf_calendar_app/app/routing/routes.dart';
import 'package:east_wolf_calendar_app/app/routing/routing.dart';
import 'package:east_wolf_calendar_app/components.dart/holidays_box.dart';
import 'package:east_wolf_calendar_app/components.dart/stat_bubble.dart';
import 'package:east_wolf_calendar_app/bloc/data_cubit/data_cubit.dart';
import 'package:east_wolf_calendar_app/bloc/login_cubit/login_cubit.dart';
import 'package:east_wolf_calendar_app/bloc/past_data_cubit/past_data_cubit.dart';
import 'package:east_wolf_calendar_app/domain/models/holidays.dart';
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

Future<void> _logout(BuildContext context) async {
    try {
      await widget.account.deleteSession(sessionId: 'current');
      context.read<LoginCubit>().logout(); // Clear cubit state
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
     final databases = Databases(client);
   // 3️⃣ List documents for the current user
    final result = await databases.listDocuments(
      databaseId: Environment.databaseId,
      collectionId: Environment.collectionId,
      queries: [
        Query.equal('userId', userId), // only this user's holidays
      ],
    );

    // 4️⃣ Convert Appwrite documents to Holiday objects
    return result.documents.map((doc) {
      return Holiday(
        startDate: DateTime.parse(doc.data['startDate']),
        endDate: DateTime.parse(doc.data['endDate']),
        reason: doc.data['reason'],   id: doc.$id,
      );
    }).toList();
  } catch (e) {
    print('Error fetching holidays: $e');
    return [];
  }
}

  @override
  Widget build(BuildContext context) {

// final userState = context.watch<LoginCubit>().state;
//     final userData = userState.userData;
// final userId = (userData is Map<String, dynamic>)
//     ? userData['\$id'] as String?
//     : null;

    return Scaffold(
      appBar: AppBar(
  centerTitle: true,
  leading: IconButton(
    icon: const Icon(Icons.arrow_back_ios_new),
    onPressed: () {
      Navigator.pop(context);
    },
  ),
  title: const Text(
    "Profile",
    style: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
    ),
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
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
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
                builder: (context, loginState) {
                  return BlocBuilder<LoginCubit, LoginState>(
  builder: (context, state) {
    return Text(
     (context.watch<LoginCubit>().state.userData as User?)?.email ?? 'No email set',
      style: const TextStyle(fontSize: 14, color: Colors.black87),
    );
  },
);
                },
              ),
              // const SizedBox(height: 30),
              // BlocBuilder<DataCubit, List<Holiday>>(
              //   builder: (context, holidays) {
              //     final daysTook = getTotalDays(holidays);
              //     final daysLeft = 21 - daysTook;

              //     return Row(
              //       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              //       children: [
              //         StatBubble(
              //           color: Colors.red,
              //           number: daysTook,
              //           label: 'Days Took',
              //         ),
              //         StatBubble(
              //           color: Colors.blue,
              //           number: daysLeft,
              //           label: 'Days Left',
              //         ),
              //       ],
              //     );
              //   },
              // ),
              const SizedBox(height: 30),
            BlocBuilder<LoginCubit, LoginState>(
  builder: (context, loginState) {
    final user = loginState.userData as User?;
    final userId = user?.$id;

    return FutureBuilder<List<Holiday>>(
      future: userId != null
          ? getUserHolidays(userId)
          : Future.value([]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text('No holidays found.');
        } else {
  final holidays = snapshot.data!;
  final daysTook = getTotalDays(holidays);
  final daysLeft = 21 - daysTook;
//   print('acum');
// print(holidays);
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
      const SizedBox(height: 20), // optional spacing
      HolidaysBox(
        title: 'Future Days Off',
        data: holidays, // ✅ List<Holiday>
        routeName: allFutureDaysRouteName,
        backgroundColorCard: Colors.blue,
      ),
    ],
  );
}

      },
    );
  },
),

              const SizedBox(height: 20),
              BlocBuilder<PastDataCubit, List<Holiday>>(
                builder: (context, holidaysFromCubit) {
                  return HolidaysBox(
                    title: 'Past Days Off',
                    data: holidaysFromCubit,
                  routeName: allPastDaysRouteName,
                    backgroundColorCard: Colors.red,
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
