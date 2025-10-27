
import 'package:east_wolf_calendar_app/components.dart/holidays_box.dart';
import 'package:east_wolf_calendar_app/components.dart/stat_bubble.dart';
import 'package:east_wolf_calendar_app/data.dart/holidays_data.dart';
import 'package:east_wolf_calendar_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Hardcoded holidays
    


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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: const [
                  StatBubble(
                    color: Colors.red,
                    number: 5,
                    label: 'Days Took',
                  ),
                  StatBubble(
                    color: Colors.blue,
                    number: 10,
                    label: 'Days Left',
                  ),
                ],
              ),
              const SizedBox(height: 30),

              // --- Future Days Off Box ---
              HolidaysBox(
  title: 'Future Days Off',
  data: holidays,
  urlRoute: '/allFutureDaysPage',
  backgroundColorCard: Colors.blue,
),
HolidaysBox(
  title: 'Past Holidays',
  data: pastHolidays,
  urlRoute: '/allPastDaysPage',
   backgroundColorCard: Colors.red,
),

            ],
          ),
        ),
      ),
    );
  }
}
