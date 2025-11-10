 import 'package:flutter/material.dart';


class DropdownButtons extends StatelessWidget {
  final DateTime currentMonth;
  final List<int> years;
  final void Function(int year) onUpdateCalendar;
  final double? width; // optional parameter to control width

  const DropdownButtons({
    super.key,
    required this.currentMonth,
    required this.years,
    required this.onUpdateCalendar,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: width, // if null, it will size automatically
        child: DropdownButton<int>(
          isExpanded: true, // makes dropdown text expand to fit width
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
                  content: Text("You can't select a year in the past!"),
                  duration: Duration(seconds: 2),
                ),
              );
              return;
            }

            onUpdateCalendar(year);
          },
        ),
      ),
    );
  }
}
