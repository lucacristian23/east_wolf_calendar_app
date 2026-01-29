// calendar.dart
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
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    Widget buildDayWidget(BuildContext context, DayValues dayValues) {
      final date = dayValues.day;
      Color backgroundColor = Colors.transparent;
      Color textColor = isDarkMode ? Colors.white : Colors.black87;
      BorderRadius borderRadius = BorderRadius.circular(6);

      final today = DateTime.now();
      final isToday = today.year == date.year && today.month == date.month && today.day == date.day;
      final isPast = date.isBefore(today);

      for (final h in holidays) {
        final isStart = date.isAtSameMomentAs(DateTime(h.startDate.year, h.startDate.month, h.startDate.day));
        final isEnd = date.isAtSameMomentAs(DateTime(h.endDate.year, h.endDate.month, h.endDate.day));
        final isBetween = date.isAfter(h.startDate) && date.isBefore(h.endDate);

        if (isStart || isEnd || isBetween) {
          if (!h.isReviewed) {
            backgroundColor = (isStart || isEnd)
                ? theme.colorScheme.primary
                : theme.colorScheme.primary.withOpacity(0.32);
            textColor = (isStart || isEnd) ? Colors.white : (isDarkMode ? Colors.white : Colors.black87);
          } else if (h.isApproved) {
            backgroundColor = (isStart || isEnd) ? Colors.green.shade600 : Colors.green.shade300;
            textColor = (isStart || isEnd) ? Colors.white : (isDarkMode ? Colors.white : Colors.black87);
          } else {
            backgroundColor = (isStart || isEnd) ? Colors.red.shade600 : Colors.red.shade300;
            textColor = (isStart || isEnd) ? Colors.white : (isDarkMode ? Colors.white : Colors.black87);
          }

          borderRadius = BorderRadius.horizontal(
            left: isStart ? const Radius.circular(12) : Radius.zero,
            right: isEnd ? const Radius.circular(12) : Radius.zero,
          );
          break;
        }
      }

      if (firstSelectedDate != null) {
        final primary = theme.colorScheme.primary;
        final primaryLight = primary.withOpacity(0.35);

        if (secondSelectedDate != null && _isWithinSelectedRange(date)) {
          if (date == firstSelectedDate || date == secondSelectedDate) {
            backgroundColor = primary;
            textColor = Colors.white;
          } else {
            backgroundColor = primaryLight;
            textColor = isDarkMode ? Colors.white : Colors.black87;
          }
          borderRadius = BorderRadius.horizontal(
            left: date == firstSelectedDate ? const Radius.circular(12) : Radius.zero,
            right: date == secondSelectedDate ? const Radius.circular(12) : Radius.zero,
          );
        } else if (secondSelectedDate == null && date == firstSelectedDate) {
          backgroundColor = theme.colorScheme.primary;
          textColor = Colors.white;
          borderRadius = BorderRadius.circular(12);
        }
      }

      // ⭐️ iOS Style: Border on top of every cell to create horizontal lines
      return Container(
        decoration: BoxDecoration(
          color: backgroundColor, // Background color for selection
          borderRadius: borderRadius,
          border: Border(
            top: BorderSide(
              color: isDarkMode ? Colors.white10 : Colors.grey.shade200, // Faint line
              width: 1,
            ),
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Day Number
            Text(
              '${date.day}',
              style: TextStyle(
                color: isPast ? textColor.withOpacity(0.5) : textColor,
                fontWeight: FontWeight.w400, // Lighter font weight like iOS
                fontSize: 18,
              ),
            ),
            if (isToday)
              Container(
                margin: const EdgeInsets.only(top: 26), // Small dot below number
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isPast ? theme.colorScheme.primary.withOpacity(0.5) : theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      // Removed margin to let it touch edges (iOS style)
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: ScrollableCleanCalendar(
        calendarController: calendarController,
        layout: Layout.DEFAULT,
        calendarCrossAxisSpacing: 0,
        calendarMainAxisSpacing: 0,
        // Remove left/right padding inside the calendar
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 120),
        showWeekdays: false,
        
        // ⭐️ IMPORTANT: This ensures the lines span full width
        // Some packages might add default padding, so we might need to check that.
        // Usually, 0 padding on parent works.
        
        dayBuilder: buildDayWidget,
      ),
    );
  }
}