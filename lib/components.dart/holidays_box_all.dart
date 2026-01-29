import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'holiday_card.dart';

class AllHolidaysBox extends StatefulWidget {
  final bool isFuture; // true = future holidays, false = past holidays

  const AllHolidaysBox({super.key, required this.isFuture});

  @override
  State<AllHolidaysBox> createState() => _AllHolidaysBoxState();
}

class _AllHolidaysBoxState extends State<AllHolidaysBox> {
  
  // ✅ Function to delete holiday
  Future<void> deleteHoliday(Holiday holiday) async {
    try {
      // 1. Validation: Prevent deleting approved holidays
      if (holiday.isApproved) {
        showInstantSnackBar(
          context, 
          "Approved holidays cannot be deleted.",
          backgroundColor: Colors.orange,
        );
        return;
      }

      // 2. Call the correct Cubit
      if (widget.isFuture) {
        await context.read<DataCubit>().removeHoliday(holiday);
      } else {
        await context.read<PastDataCubit>().removeHoliday(holiday);
      }

      // 3. Handle Success
      if (mounted) {
        showInstantSnackBar(context, "Holiday deleted!", backgroundColor: Colors.red);
      }
    } catch (e) {
      if (mounted) {
        showInstantSnackBar(
          context, 
          "Failed to delete holiday: $e", 
          backgroundColor: Colors.red,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ⭐️ Dynamic BlocBuilder: Listens to the correct cubit
    return BlocBuilder(
      bloc: widget.isFuture
          ? context.read<DataCubit>()
          : context.read<PastDataCubit>(),
      builder: (context, List<Holiday> holidays) {
        if (holidays.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                "No holidays found.",
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? Colors.white54 
                      : Colors.grey,
                ),
              ),
            ),
          );
        }

        return Container(
          width: double.infinity,
          // Removed background color and decoration. 
          // The cards now "float" on the page background.
          padding: const EdgeInsets.symmetric(horizontal: 4), 
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: holidays.map((h) {
              return HolidayCard(
                holiday: h,
                onDelete: deleteHoliday,
                isFuture: widget.isFuture,
                // backgroundColor: removed, HolidayCard handles it internally now
              );
            }).toList(),
          ),
        );
      },
    );
  }
}