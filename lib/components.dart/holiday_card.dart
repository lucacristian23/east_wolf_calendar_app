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
  final bool isFuture;

  const HolidayCard({
    super.key,
    required this.holiday,
    required this.onDelete,
    required this.backgroundColor,
    this.isFuture = true,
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

                  // Guard clause 1: Start date after end date
                  if (start.isAfter(end)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content:
                              Text('Start date cannot be after end date.')),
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

                  // ⭐️ Guard clause 3: Check against exact Profile availability
                  print('\n========== DEBUG: GUARD CLAUSE 3 START ==========');
                  
                  // 1. Calculate old duration (the holiday we are about to modify)
                  int oldDuration = 0;
                  // Only count it if it wasn't rejected.
                  if (!(holiday.isReviewed && !holiday.isApproved)) {
                    oldDuration =
                        holiday.endDate.difference(holiday.startDate).inDays + 1;
                  }
                  print('DEBUG: Holiday ID being edited: ${holiday.id}');
                  print('DEBUG: Is Rejected? ${holiday.isReviewed && !holiday.isApproved}');
                  print('DEBUG: Old Duration (to subtract): $oldDuration days');

                  // 2. Get TOTAL days taken currently (This comes from the helper that sums everything in state)
                  final int totalDaysTaken = getTotalDays(context);
                  print('DEBUG: Total Days Taken (from helper): $totalDaysTaken days');

                  // 3. Calculate what the total would be WITHOUT this holiday
                  final int daysTakenByOthers = totalDaysTaken - oldDuration;
                  print('DEBUG: Days Taken by Others (Total - Old): $daysTakenByOthers days');

                  // 4. Calculate available days for this edit
                  final int availableDays = 21 - daysTakenByOthers;
                  print('DEBUG: Max Allowance: 21 days');
                  print('DEBUG: Available Days for THIS edit (21 - Others): $availableDays days');

                  // 5. Calculate new duration
                  final int newDuration = end.difference(start).inDays + 1;
                  print('DEBUG: Proposed New Start: $start');
                  print('DEBUG: Proposed New End: $end');
                  print('DEBUG: Proposed New Duration: $newDuration days');

                  // 6. Compare
                  print('DEBUG: CHECK -> Is $newDuration > $availableDays ?');
                  
                  if (newDuration > availableDays) {
                    print('DEBUG: RESULT -> REJECTED. Limit exceeded.');
                    print('==================================================\n');
                    
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(
                              'You have $availableDays days available. This edit requires $newDuration days.')),
                    );
                    return;
                  }
                  
                  print('DEBUG: RESULT -> APPROVED. Proceeding to save.');
                  print('==================================================\n');

                  // ⭐️ CALL THE CUBIT FUNCTION
                  final pastHolidays = context.read<PastDataCubit>().state;
                  final error = await context.read<DataCubit>().editHoliday(
                        originalHoliday: holiday,
                        startDayController: startDayController,
                        startMonthController: startMonthController,
                        startYearController: startYearController,
                        endDayController: endDayController,
                        endMonthController: endMonthController,
                        endYearController: endYearController,
                        reasonController: reasonController,
                        pastHolidays: pastHolidays,
                      );

                  if (context.mounted) {
                    if (error == null) {
                      Navigator.of(dialogContext).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Holiday updated successfully!')),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(error)),
                      );
                    }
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

    // ⭐️ 1. Define the card content separately (The visual part)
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

    // ⭐️ 2. Check if it is a future holiday
    // If NOT future (past), return just the visual card (Unslidable)
    if (!isFuture) {
      return cardContent;
    }

    // ⭐️ 3. If FUTURE, wrap in Slidable to allow actions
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