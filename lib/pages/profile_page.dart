
import 'package:east_wolf_calendar_app/components.dart/holidays_box.dart';
import 'package:east_wolf_calendar_app/components.dart/stat_bubble.dart';
import 'package:east_wolf_calendar_app/cubits/data_cubit.dart';
import 'package:east_wolf_calendar_app/cubits/login_cubit.dart';
import 'package:east_wolf_calendar_app/cubits/past_data_cubit.dart';
import 'package:east_wolf_calendar_app/models.dart/holidays.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Hardcoded holidays
    
int getTotalDays(List<Holiday> list) {
  return list.fold(
    0,
    (sum, h) => sum + h.endDate.difference(h.startDate).inDays + 1,
  );
}

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () {
            GoRouter.of(context).go('/calendarPage');
          },
        ),
        title: const Text(
          "Profile",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Email section ---
              const Text(
                'Email',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              BlocBuilder<LoginCubit, String>(
                builder: (context, email) {
                  return Text(
                    email.isNotEmpty ? email : 'No email set',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),

              // --- Buline Row ---
             BlocBuilder<DataCubit, List<Holiday>>(
  builder: (context, holidays) {
    final daysTook = getTotalDays(holidays);
    final daysLeft = 21 - daysTook; // assuming 21 total days allowed

    return Row(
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
    );
  },
),
              const SizedBox(height: 30),

              // --- Future Days Off Box ---
              BlocBuilder<DataCubit, List<Holiday>>(
  builder: (context, holidaysFromCubit) {
    return HolidaysBox(
      title: 'Future Days Off',
      data: holidaysFromCubit, // ✅ now coming from the cubit
      urlRoute: '/allFutureDaysPage',
      backgroundColorCard: Colors.blue,
    );
  },
),
BlocBuilder<PastDataCubit, List<Holiday>>(
  builder: (context, holidaysFromCubit) {
    return HolidaysBox(
      title: 'Past Days Off',
      data: holidaysFromCubit, // ✅ now coming from the cubit
      urlRoute: '/allPastDaysPage',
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
