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
    final screenHeight = MediaQuery.of(context).size.height;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    Widget buildDayWidget(BuildContext context, DayValues dayValues) {
      final date = dayValues.day;

      Color backgroundColor = Colors.transparent;
      Color textColor = isDarkMode ? Colors.white : Colors.black87;
      BorderRadius borderRadius = BorderRadius.circular(6);

      final today = DateTime.now();
      final isToday =
          today.year == date.year && today.month == date.month && today.day == date.day;
      final isPast = date.isBefore(today);

      for (final h in holidays) {
        final isStart = date.isAtSameMomentAs(
          DateTime(h.startDate.year, h.startDate.month, h.startDate.day),
        );
        final isEnd = date.isAtSameMomentAs(
          DateTime(h.endDate.year, h.endDate.month, h.endDate.day),
        );
        final isBetween = date.isAfter(h.startDate) && date.isBefore(h.endDate);

        if (isStart || isEnd || isBetween) {
          if (!h.isReviewed) {
            backgroundColor = (isStart || isEnd)
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.primary.withOpacity(0.32);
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
        final primary = Theme.of(context).colorScheme.primary;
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
          backgroundColor = Theme.of(context).colorScheme.primary;
          textColor = Colors.white;
          borderRadius = BorderRadius.circular(12);
        }
      }

      return Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: borderRadius,
            ),
            alignment: Alignment.center,
            child: Text(
              '${date.day}',
              style: TextStyle(
                color: isPast ? textColor.withOpacity(0.5) : textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (isToday)
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
            ),
          if (isToday)
            Text(
              '${date.day}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      );
    }

    // ⭐️ REPLACED CARD WITH CONTAINER FOR BETTER SHADOW CONTROL
    return Container(
      width: double.infinity,
      height: screenHeight * 0.46,
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white, // Match Card theme logic
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDarkMode ? Colors.black.withOpacity(0.5) : Colors.grey.withOpacity(0.2), // Darker shadow for dark mode
            blurRadius: 10,
            spreadRadius: 2, // Spreads shadow on all sides
            offset: const Offset(0, 0), // Centered shadow
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ScrollableCleanCalendar(
            calendarController: calendarController,
            layout: Layout.BEAUTY,
            calendarCrossAxisSpacing: 0,
            calendarMainAxisSpacing: 4,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            dayBuilder: buildDayWidget,
          ),
        ),
      ),
    );
  }
}