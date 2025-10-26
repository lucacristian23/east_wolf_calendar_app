
import 'package:east_wolf_calendar_app/components.dart/holidays_box_all.dart';
import 'package:east_wolf_calendar_app/data.dart/holidays_data.dart';
import 'package:flutter/material.dart';

class AllFutureDaysPage extends StatelessWidget {
  const AllFutureDaysPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Hardcoded holidays (for preview)
    

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'All Future Holidays',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: AllHolidaysBox(
            data: holidays,
          ),
        ),
      ),
    );
  }
}