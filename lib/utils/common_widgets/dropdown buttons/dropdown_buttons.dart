import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DropdownButtons extends StatelessWidget {
  final DateTime currentMonth;
  final List<int> years;
  final void Function(int year) onUpdateCalendar;
  final double? width;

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
        width: width,
        // 1. Instead of a DropdownButton, we use a clickable container
        // that shows the current value.
        child: GestureDetector(
          onTap: () => _showYearPicker(context),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  currentMonth.year.toString(),
                  style: const TextStyle(fontSize: 16),
                ),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showYearPicker(BuildContext context) {
    // Find the index of the currently selected year to set the initial scroll position
    final int initialIndex = years.indexOf(currentMonth.year);
    final int safeIndex = initialIndex != -1 ? initialIndex : 0;

    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 250,
        color: Colors.white, // Background color of the picker sheet
        child: Column(
          children: [
            // Optional: A "Done" button bar
            SizedBox(
              height: 50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CupertinoButton(
                    child: const Text('Done'),
                    onPressed: () => Navigator.of(context).pop(),
                  )
                ],
              ),
            ),
            // The Scrollable Wheel
            Expanded(
              child: CupertinoPicker(
                backgroundColor: Colors.white,
                itemExtent: 32, // Height of each item
                scrollController: FixedExtentScrollController(initialItem: safeIndex),
                onSelectedItemChanged: (index) {
                  final selectedYear = years[index];
                  final currentYear = DateTime.now().year;

                  // Your existing validation logic
                  if (selectedYear < currentYear) {
                    // Note: In a picker, showing a snackbar immediately while scrolling
                    // might be spammy. You might want to just snap back or ignore it.
                    // For now, I kept your logic:
                    ScaffoldMessenger.of(context).hideCurrentSnackBar(); 
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("You can't select a year in the past!"),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                    return;
                  }

                  onUpdateCalendar(selectedYear);
                },
                children: years.map((year) => Center(child: Text(year.toString()))).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}