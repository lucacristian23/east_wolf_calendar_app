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

  // Default colors
  Color backgroundColor = Colors.transparent;
  Color textColor = Colors.black87;
  BorderRadius borderRadius = BorderRadius.circular(6);

  // Check holidays first
  for (final h in holidays) {
    final isStart = date.isAtSameMomentAs(
        DateTime(h.startDate.year, h.startDate.month, h.startDate.day));
    final isEnd = date.isAtSameMomentAs(
        DateTime(h.endDate.year, h.endDate.month, h.endDate.day));
    final isBetween = date.isAfter(h.startDate) && date.isBefore(h.endDate);

    if (isStart || isEnd || isBetween) {
      // Set holiday colors
      if (!h.isReviewed) {
        backgroundColor = (isStart || isEnd)
            ? const Color(0xFF5A9BD8)
            : const Color(0xFFB3D4F7);
        textColor = (isStart || isEnd) ? Colors.white : Colors.black87;
      } else if (h.isApproved) {
        backgroundColor = (isStart || isEnd)
            ? Colors.green.shade400
            : Colors.green.shade200;
        textColor = (isStart || isEnd) ? Colors.white : Colors.black87;
      } else {
        backgroundColor = (isStart || isEnd)
            ? Colors.red.shade400
            : Colors.red.shade200;
        textColor = (isStart || isEnd) ? Colors.white : Colors.black87;
      }

      // Rounded corners for holiday ranges
      borderRadius = BorderRadius.horizontal(
        left: isStart ? const Radius.circular(12) : Radius.zero,
        right: isEnd ? const Radius.circular(12) : Radius.zero,
      );

      break; // stop at first match
    }
  }

  // ✅ Now overlay selected-date logic
  if (firstSelectedDate != null) {
    if (secondSelectedDate != null && _isWithinSelectedRange(date)) {
      if (date == firstSelectedDate || date == secondSelectedDate) {
        backgroundColor = const Color(0xFF5A9BD8);
        textColor = Colors.white;
      } else {
        backgroundColor = const Color(0xFFB3D4F7);
        textColor = Colors.black87;
      }
      // Rounded corners for selected range
      borderRadius = BorderRadius.horizontal(
        left: date == firstSelectedDate ? const Radius.circular(12) : Radius.zero,
        right: date == secondSelectedDate ? const Radius.circular(12) : Radius.zero,
      );
    } else if (secondSelectedDate == null && date == firstSelectedDate) {
      // Single selection
      backgroundColor = const Color(0xFF5A9BD8);
      textColor = Colors.white;
      borderRadius = BorderRadius.circular(12);
    }
  }

  return Container(
    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: borderRadius,
    ),
    alignment: Alignment.center,
    child: Text(
      '${date.day}',
      style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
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