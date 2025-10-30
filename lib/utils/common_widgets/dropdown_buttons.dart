  import 'package:flutter/material.dart';

class DropdownButtons extends StatelessWidget {
  final DateTime currentMonth;
  final List<int> years;
  final List<int> months;
  final void Function(int year, int month) onUpdateCalendar;

  const DropdownButtons({
    super.key,
    required this.currentMonth,
    required this.years,
    required this.months,
    required this.onUpdateCalendar,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // === Year dropdown ===
        DropdownButton<int>(
          value: currentMonth.year,
          items: years
              .map(
                (year) => DropdownMenuItem(
                  value: year,
                  child: Text(year.toString()),
                ),
              )
              .toList(),
          onChanged: (year) {
            if (year == null) return;

            final currentYear = DateTime.now().year;
            if (year < currentYear) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("You can't select a date in the past!"),
                  duration: Duration(seconds: 2),
                ),
              );
              return;
            }

            onUpdateCalendar(year, currentMonth.month);
          },
        ),

        const SizedBox(width: 10),

        // === Month dropdown ===
        DropdownButton<int>(
          value: currentMonth.month,
          items: months
              .map(
                (month) => DropdownMenuItem(
                  value: month,
                  child: Text(
                    "$month - ${[
                      '',
                      'January',
                      'February',
                      'March',
                      'April',
                      'May',
                      'June',
                      'July',
                      'August',
                      'September',
                      'October',
                      'November',
                      'December'
                    ][month]}",
                  ),
                ),
              )
              .toList(),
          onChanged: (month) {
            if (month == null) return;

            final now = DateTime.now();

            if (currentMonth.year == now.year && month < now.month) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("You can't select a past month!"),
                  duration: Duration(seconds: 2),
                ),
              );
              return;
            }

            onUpdateCalendar(currentMonth.year, month);
          },
        ),
      ],
    );
  }
}
