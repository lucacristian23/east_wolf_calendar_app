import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:east_wolf_calendar_app/components.dart/components.dart';

class AllPastDaysPage extends StatelessWidget {
  const AllPastDaysPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
  icon: const Icon(
    Icons.arrow_back_ios_new,
    size: 24,
  ),
  onPressed: () => Navigator.pop(context),
),
        title: const Text(
          "All Past Holidays",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
    body: Padding(
  padding: const EdgeInsets.symmetric(horizontal: 16),
  child: Align(
    alignment: Alignment.topCenter,
    child: Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 52  ), // ← increase bottom here
      child: BlocBuilder<DataCubit, List<Holiday>>(
        builder: (context, holidays) {
          if (holidays.isEmpty) {
            return const Center(
              child: Text(
                "No future holidays found.",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return AllHolidaysBox(isFuture: false);
        },
      ),
    ),
  ),
),

    );
  }
}
