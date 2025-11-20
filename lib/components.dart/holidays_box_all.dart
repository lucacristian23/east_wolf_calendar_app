import 'package:east_wolf_calendar_app/app/routing/routing.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils.dart/snackbar_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'holiday_card.dart';

class AllHolidaysBox extends StatelessWidget {
  final bool isFuture; // true → future holidays, false → past holidays

  const AllHolidaysBox({super.key, required this.isFuture});

  /// Determine the color of a holiday card based on its status
  Color _getHolidayCardColor(Holiday holiday) {
    if (!holiday.isReviewed) return Colors.blue.shade100; // Not reviewed
    if (holiday.isApproved) return Colors.green.shade100; // Approved
    return Colors.red.shade100; // Rejected
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder(
      bloc: isFuture ? context.read<DataCubit>() : context.read<PastDataCubit>(),
      builder: (context, List<Holiday> holidays) {
// 🔹 Debug: print each holiday in the cubit
      debugPrint('------ ${isFuture ? "Future" : "Past"} Holidays ------');
      for (var h in holidays) {
        debugPrint(
            'Holiday id: ${h.id}, start: ${h.startDate}, end: ${h.endDate}, reviewed: ${h.isReviewed}, approved: ${h.isApproved}');
      }
      debugPrint('---------------------------------------');



        if (holidays.isEmpty) {
          return const Center(child: Text("No holidays found."));
        }

        /// Delete function updated for Firebase
        Future<void> deleteHoliday(Holiday holiday) async {
          try {
            // ✅ Prevent deleting approved holidays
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
            if (isFuture) {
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
