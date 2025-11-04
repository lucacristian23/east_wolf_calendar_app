import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:flutter/material.dart';
import 'package:scrollable_clean_calendar/controllers/clean_calendar_controller.dart';
import 'package:scrollable_clean_calendar/models/day_values_model.dart';
import 'package:scrollable_clean_calendar/scrollable_clean_calendar.dart';
import 'package:scrollable_clean_calendar/utils/enums.dart';

class Calendar extends StatelessWidget {
  final CleanCalendarController calendarController;
  final List<Holiday> holidays;
  final DateTime? firstSelectedDate;
  final DateTime? secondSelectedDate;

  const Calendar({
    super.key,
    required this.calendarController,
    this.holidays = const [],
    this.firstSelectedDate,
    this.secondSelectedDate,
  });

  bool _isWithinSelectedRange(DateTime date) {
    if (firstSelectedDate == null || secondSelectedDate == null) return false;
    final start = firstSelectedDate!.isBefore(secondSelectedDate!)
        ? firstSelectedDate!
        : secondSelectedDate!;
    final end = firstSelectedDate!.isAfter(secondSelectedDate!)
        ? firstSelectedDate!
        : secondSelectedDate!;
    return !date.isBefore(start) && !date.isAfter(end);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

  Widget _buildDayWidget(BuildContext context, DayValues dayValues) {
  final date = dayValues.day;
  Color backgroundColor = Colors.transparent;
  Color textColor = Colors.black87;

  bool isHolidayDay = false;

  // 🗓️ Check if this day is part of a holiday
  for (final h in holidays) {
    final isStart = date.isAtSameMomentAs(DateTime(
      h.startDate.year,
      h.startDate.month,
      h.startDate.day,
    ));
    final isEnd = date.isAtSameMomentAs(DateTime(
      h.endDate.year,
      h.endDate.month,
      h.endDate.day,
    ));
    final isBetween = date.isAfter(h.startDate) && date.isBefore(h.endDate);

    if (isStart || isEnd || isBetween) {
      isHolidayDay = true;

      // Unreviewed holiday (blue tones)
      if (!h.isReviewed) {
        if (isStart || isEnd) {
          backgroundColor = const Color(0xFF5A9BD8); // darker blue
          textColor = Colors.white;
        } else {
          backgroundColor = const Color(0xFFB3D4F7); // lighter blue
          textColor = Colors.black87;
        }
      }

      // Approved holiday (green tones)
      else if (h.isApproved) {
        if (isStart || isEnd) {
          backgroundColor = Colors.green.shade400;
          textColor = Colors.white;
        } else {
          backgroundColor = Colors.green.shade200;
          textColor = Colors.black87;
        }
      }

      // Rejected holiday (red tones)
      else {
        if (isStart || isEnd) {
          backgroundColor = Colors.red.shade400;
          textColor = Colors.white;
        } else {
          backgroundColor = Colors.red.shade200;
          textColor = Colors.black87;
        }
      }

      break; // ✅ Stop after first match to avoid overlapping logic
    }
  }

  // ✅ User’s selected range (overrides holidays visually)
  if (!isHolidayDay) {
    if (firstSelectedDate != null &&
        secondSelectedDate != null &&
        _isWithinSelectedRange(date)) {
      if (date == firstSelectedDate || date == secondSelectedDate) {
        backgroundColor = const Color(0xFF5A9BD8); // darker blue for edges
        textColor = Colors.white;
      } else {
        backgroundColor = const Color(0xFFB3D4F7); // lighter blue between
        textColor = Colors.black87;
      }
    } else if (firstSelectedDate != null &&
        secondSelectedDate == null &&
        date == firstSelectedDate) {
      backgroundColor = const Color(0xFF5A9BD8);
      textColor = Colors.white;
    }
  }

  return Container(
    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(8),
    ),
    alignment: Alignment.center,
    child: Text(
      "${date.day}",
      style: TextStyle(
        color: textColor,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}



    return SizedBox(
      width: double.infinity,
      height: screenHeight * 0.46,
      child: Card(
        elevation: 3,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ScrollableCleanCalendar(
            calendarController: calendarController,
            layout: Layout.BEAUTY,
            calendarCrossAxisSpacing: 0,
            calendarMainAxisSpacing: 4,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            dayBuilder: _buildDayWidget,
          ),
        ),
      ),
    );
  }
}



// import 'package:flutter/material.dart';
// import 'package:scrollable_clean_calendar/controllers/clean_calendar_controller.dart';
// import 'package:scrollable_clean_calendar/scrollable_clean_calendar.dart';
// import 'package:scrollable_clean_calendar/utils/enums.dart';

// class Calendar extends StatelessWidget {
//   final CleanCalendarController calendarController;

//   const Calendar({super.key, required this.calendarController});

//   @override
//   Widget build(BuildContext context) {
//     final screenHeight = MediaQuery.of(context).size.height;

//     return SizedBox(
//       width: double.infinity,
//       height: screenHeight * 0.46,
//       child: Card(
//         elevation: 3,
//         margin: EdgeInsets.zero,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         child: Padding(
//           padding: const EdgeInsets.all(8.0),
//           child: ScrollableCleanCalendar(
//             calendarController: calendarController,
//             layout: Layout.BEAUTY,
//             calendarCrossAxisSpacing: 0,
//             daySelectedBackgroundColor: const Color(0xFF5A9BD8),
//             daySelectedBackgroundColorBetween: const Color(0xFFB3D4F7),
//           ),
//         ),
//       ),
//     );
//   }
// }