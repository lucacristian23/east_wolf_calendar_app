import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/models/models.dart';
import 'package:east_wolf_calendar_app/utils/functions/getTotalDays/get_total_days.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class HolidayCard extends StatelessWidget {
  final Holiday holiday;
  final void Function(Holiday) onDelete;
  final Color backgroundColor;
  final bool isFuture; // ⭐️ 1. New property

  const HolidayCard({
    super.key,
    required this.holiday,
    required this.onDelete,
    required this.backgroundColor,
    this.isFuture = true, // ⭐️ 2. Default value is true
  });

  Future<void> _showEditHolidayModal(
    BuildContext context,
    Holiday holiday,
  ) async {
    final theme = Theme.of(context);

    // Controllers for start date
    final startDayController = TextEditingController(
      text: holiday.startDate.day.toString(),
    );
    final startMonthController = TextEditingController(
      text: holiday.startDate.month.toString(),
    );
    final startYearController = TextEditingController(
      text: holiday.startDate.year.toString(),
    );

    // Controllers for end date
    final endDayController = TextEditingController(
      text: holiday.endDate.day.toString(),
    );
    final endMonthController = TextEditingController(
      text: holiday.endDate.month.toString(),
    );
    final endYearController = TextEditingController(
      text: holiday.endDate.year.toString(),
    );

    // Reason controller
    final reasonController = TextEditingController(text: holiday.reason);

    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Edit Holiday'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Start Date
                Text(
                  'Start Date',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildSmallDateField(startDayController, 'DD'),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Text('/'),
                    ),
                    _buildSmallDateField(startMonthController, 'MM'),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Text('/'),
                    ),
                    _buildSmallDateField(startYearController, 'YYYY', flex: 2),
                  ],
                ),
                const SizedBox(height: 16),

                // End Date
                Text(
                  'End Date',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildSmallDateField(endDayController, 'DD'),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Text('/'),
                    ),
                    _buildSmallDateField(endMonthController, 'MM'),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Text('/'),
                    ),
                    _buildSmallDateField(endYearController, 'YYYY', flex: 2),
                  ],
                ),
                const SizedBox(height: 16),

                // Reason
                Text(
                  'Reason',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: reasonController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Enter reason...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            ElevatedButton(
              child: const Text('Save'),
              onPressed: () async {
                try {
                  final start = DateTime(
                    int.parse(startYearController.text),
                    int.parse(startMonthController.text),
                    int.parse(startDayController.text),
                  );
                  final end = DateTime(
                    int.parse(endYearController.text),
                    int.parse(endMonthController.text),
                    int.parse(endDayController.text),
                  );
                  final updatedReason = reasonController.text.trim();

                  // Guard clause 1: Start date after end date
                  if (start.isAfter(end)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Start date cannot be after end date.')),
                    );
                    return;
                  }

                  // Guard clause 2: Start date in the past
                  final today = DateTime.now();
                  if (start.isBefore(
                      DateTime(today.year, today.month, today.day))) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Start date cannot be in the past.')),
                    );
                    return;
                  }

                  // Guard clause 3: Exceeding holiday limit
                  int currentUsedDays = getTotalDays(context);

                  // Subtract days from the holiday being edited
                  final oldHolidayDays =
                      holiday.endDate.difference(holiday.startDate).inDays + 1;
                  currentUsedDays -= oldHolidayDays;

                  // Days for the new edited holiday
                  final newHolidayDays = end.difference(start).inDays + 1;

                  if (currentUsedDays + newHolidayDays > 21) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text(
                              'Editing this holiday would exceed your available holidays.')),
                    );
                    return;
                  }

                  final updatedHoliday = holiday.copyWith(
                    startDate: start,
                    endDate: end,
                    reason: updatedReason,
                  );

                  // Update Firebase here
                  await FirebaseFirestore.instance
                      .collection('holidays')
                      .doc(holiday.id)
                      .update({
                    'startDate': start.toIso8601String(),
                    'endDate': end.toIso8601String(),
                    'reason': updatedReason,
                  });

                  final isPast = end.isBefore(today);

                  final pastCubit = context.read<PastDataCubit>();
                  final futureCubit = context.read<DataCubit>();

                  if (isPast) {
                    final index = pastCubit.state
                        .indexWhere((h) => h.id == holiday.id);
                    if (index == -1) {
                      throw Exception('Holiday not found in PastDataCubit!');
                    }
                    pastCubit.updateHolidayAtIndex(index, updatedHoliday);
                  } else {
                    final index = futureCubit.state
                        .indexWhere((h) => h.id == holiday.id);
                    if (index == -1) {
                      throw Exception('Holiday not found in DataCubit!');
                    }
                    futureCubit.updateHolidayAtIndex(index, updatedHoliday);
                  }

                  if (context.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to update holiday: $e')),
                    );
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  /// Helper for date input fields
  Widget _buildSmallDateField(
    TextEditingController controller,
    String hint, {
    int flex = 1,
  }) {
    return Expanded(
      flex: flex,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          hintText: hint,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 8,
            horizontal: 4,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final startStr =
        '${holiday.startDate.day}/${holiday.startDate.month}/${holiday.startDate.year}';
    final endStr =
        '${holiday.endDate.day}/${holiday.endDate.month}/${holiday.endDate.year}';

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // ⭐️ 3. Define card content separately
    final cardContent = ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(8),
        bottomLeft: Radius.circular(8),
      ),
      child: Container(
        width: double.infinity,
        height: 60,
        color: backgroundColor,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Start date
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Start',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color.fromARGB(137, 252, 252, 252),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  startStr,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode
                        ? const Color.fromARGB(255, 238, 234, 234)
                        : const Color.fromARGB(255, 0, 0, 0),
                  ),
                ),
              ],
            ),

            // End date
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'Off',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color.fromARGB(137, 252, 252, 252),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  endStr,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode
                        ? const Color.fromARGB(255, 238, 234, 234)
                        : const Color.fromARGB(255, 0, 0, 0),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    // ⭐️ 4. If not future, simply return content (No Slidable)
    if (!isFuture) {
      return cardContent;
    }

    // ⭐️ 5. If future, allow sliding for edit/delete
    return Slidable(
      key: ValueKey(holiday.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.4,
        children: [
          // Edit button
          SlidableAction(
            onPressed: (_) => _showEditHolidayModal(context, holiday),
            backgroundColor: const Color(0xFFE9881F),
            foregroundColor: Colors.white,
            icon: Icons.edit,
          ),

          // Delete button
          SlidableAction(
            onPressed: (_) async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Time'),
                  content: const Text(
                    'Are you sure you want to delete those days off?',
                    textAlign: TextAlign.center,
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Go Back'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Yes'),
                    ),
                  ],
                ),
              );

              if (confirmed == true) {
                onDelete(holiday);
              }
            },
            backgroundColor: const Color.fromARGB(255, 189, 32, 21),
            foregroundColor: Colors.white,
            icon: Icons.delete,
          ),
        ],
      ),
      child: cardContent,
    );
  }
}
// Debug helper
    // void debugHolidayUpdate(String cubitName, List<Holiday> state, Holiday updatedHoliday) {

    //   for (int i = 0; i < state.length; i++) {
    //     final h = state[i];

    //   }

    //   final index = state.indexWhere((h) => h.id == updatedHoliday.id);
    //   if (index == -1) {

    //   } else {
    //     final oldHoliday = state[index];
    //     print('✅ Found at index $index');
    //     print('Before: Start=${oldHoliday.startDate}, End=${oldHoliday.endDate}, Reason=${oldHoliday.reason}');
    //     print('After:  Start=${updatedHoliday.startDate}, End=${updatedHoliday.endDate}, Reason=${updatedHoliday.reason}');
    //   }

    //   print('=== [$cubitName] Holiday Debug End ===\n');
    // }
