import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'holiday_card.dart';

class AllHolidaysBox extends StatefulWidget {
  final bool isFuture; // true = future holidays, false = past holidays

  const AllHolidaysBox({super.key, required this.isFuture});

  @override
  State<AllHolidaysBox> createState() => _AllHolidaysBoxState();
}

class _AllHolidaysBoxState extends State<AllHolidaysBox> {
  /// Determine the color of a holiday card based on its status
  Color _getHolidayCardColor(Holiday holiday) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // 1. PENDING (Blue/Indigo)
    if (!holiday.isReviewed) {
      return isDarkMode 
          ? const Color(0xFF283593) // Deep Indigo (Dark Mode) - Fits purple background well
          : const Color.fromARGB(255, 183, 204, 229); // Soft Crisp Blue (Light Mode)
    }
    
    // 2. APPROVED (Green/Teal)
    if (holiday.isApproved) {
      return isDarkMode 
          ? const Color(0xFF00695C) // Rich Teal (Dark Mode) - Better contrast than forest green
          : const Color.fromARGB(255, 159, 229, 176); // Soft Mint Green (Light Mode)
    }
    
    // 3. REJECTED (Red/Ruby)
    return isDarkMode 
        ? const Color(0xFF880E4F) // Deep Ruby/Burgundy (Dark Mode) - Looks premium on purple
        : const Color.fromARGB(255, 244, 165, 165); // Soft Rose (Light Mode)
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder(
      bloc: widget.isFuture
          ? context.read<DataCubit>()
          : context.read<PastDataCubit>(),
      builder: (context, List<Holiday> holidays) {
        if (holidays.isEmpty) {
          return const Center(child: Text("No holidays found."));
        }

        Future<void> deleteHoliday(Holiday holiday) async {
          try {
            //  Prevent deleting approved holidays
            if (holiday.isApproved) {
              showInstantSnackBar(context, 'Holiday deleted!');
              return;
            }

            // Delete from Firebase
            await FirebaseFirestore.instance
                .collection('holidays')
                .doc(holiday.id)
                .delete();

            // Delete from the correct cubit
            if (widget.isFuture) {
              context.read<DataCubit>().removeHoliday(holiday);
            } else {
              context.read<PastDataCubit>().removeHoliday(holiday);
            }

            showInstantSnackBar(context, 'Holiday deleted!');
          } catch (e) {
            showInstantSnackBar(context, 'Failed to delete holiday: $e');
          }
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: holidays.map((h) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: HolidayCard(
                  holiday: h,
                  onDelete: deleteHoliday,
                  backgroundColor: _getHolidayCardColor(h),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
