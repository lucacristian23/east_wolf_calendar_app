import 'package:east_wolf_calendar_app/bloc/data_cubit/data_cubit.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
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
          icon: const Icon(Icons.arrow_back_ios_new),
           onPressed: () {
               
                 Navigator.pop(context);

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
          child: BlocBuilder<DataCubit, List<Holiday>>(
            builder: (context, pastHolidays) {
              return AllHolidaysBox(
               
              );
            },
          ),
        ),
      ),
    );
  }
}
