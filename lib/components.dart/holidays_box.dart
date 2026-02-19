import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/models/holiday.dart';
import 'holiday_card.dart';
import 'package:go_router/go_router.dart';

class HolidaysBox extends StatefulWidget {
  final String title; // 'Future Days Off' or 'Past Days Off'
  final List<Holiday> data;
  final String routeName;
  final Future<void> Function()? onHolidayDeleted;
  final bool isFuture; 

  const HolidaysBox({
    super.key,
    required this.title,
    required this.data,
    required this.routeName,
    this.onHolidayDeleted,
    this.isFuture = true,
  });

  @override
  State<HolidaysBox> createState() => _HolidaysBoxState();
}

class _HolidaysBoxState extends State<HolidaysBox> {
  
  Future<void> deleteHoliday(Holiday holiday) async {
    try {
      // ⭐️ Validation: Ensure users can't delete approved history by mistake
      // Only allow deleting if it's in the future OR if it was rejected in the past
      final bool isActuallyPast = holiday.endDate.isBefore(DateTime.now());
      final bool isRejected = holiday.isReviewed && !holiday.isApproved;

      if (isActuallyPast && !isRejected) {
        showInstantSnackBar(
          context, 
          "Only rejected past holidays can be deleted.",
          backgroundColor: Colors.orange,
        );
        return;
      }

      if (widget.isFuture) {
        context.read<DataCubit>().removeHoliday(holiday);
      } else {
        context.read<PastDataCubit>().removeHoliday(holiday);
      }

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
    final theme = Theme.of(context);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDarkMode
        ? const Color.fromARGB(255, 238, 234, 234)
        : const Color.fromARGB(255, 0, 0, 0);

  if (widget.data.isEmpty) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 16),
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDarkMode 
            ? Colors.white.withOpacity(0.05) 
            : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDarkMode 
              ? Colors.white.withOpacity(0.1) 
              : Colors.grey.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Center(
        child: Text(
          'No holidays booked in the future.',
          // ⭐️ Uses the exact same style as the past holidays section
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ),
  );
}

    // Show only last 2 holidays
    final displayedHolidays = widget.data.length > 2
        ? widget.data
            .sublist(widget.data.length - 2)
            .reversed
            .toList() 
        : widget.data.reversed.toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              TextButton(
                onPressed: () => context.pushNamed(widget.routeName),
                child: Text(
                  'See all',
                  style: TextStyle(fontSize: 14, color: textColor.withOpacity(0.8)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // Holiday cards
          ...displayedHolidays.map(
            (h) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: HolidayCard(
                holiday: h,
                onDelete: deleteHoliday,
                // ⭐️ THE FIX: Pass isPast explicitly based on the box type
                isFuture: widget.isFuture,
                isPast: !widget.isFuture, 
              ),
            ),
          ),
        ],
      ),
    );
  }
}