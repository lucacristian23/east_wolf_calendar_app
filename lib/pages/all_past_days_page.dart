import 'package:east_wolf_calendar_app/components.dart/holidays_box_all.dart';
import 'package:east_wolf_calendar_app/data.dart/holidays_data.dart';
import 'package:east_wolf_calendar_app/main.dart';
import 'package:east_wolf_calendar_app/models.dart/holidays.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AllPastDaysPage extends StatelessWidget {
  const AllPastDaysPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Hardcoded holidays (for preview)
    

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () {
            GoRouter.of(context).go('/profilePage');
          },
        ),
        title: const Text(
          "All Past Holidays",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: BlocBuilder<PastDataCubit, List<Holiday>>(
  builder: (context, pastHolidays) {
    return AllHolidaysBox(
      data: pastHolidays, // comes from the cubit
      backgroundColorCard: Colors.red,
    );
  },
),

        ),
      ),
    );
  }
}