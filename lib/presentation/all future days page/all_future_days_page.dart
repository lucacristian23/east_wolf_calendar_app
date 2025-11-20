
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/app/app.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:east_wolf_calendar_app/components.dart/components.dart';

class AllFutureDaysPage extends StatelessWidget {
  const AllFutureDaysPage({super.key});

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
          "All Future Holidays",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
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

            return AllHolidaysBox(isFuture: true);
          },
        ),
      ),
    );
  }
}
