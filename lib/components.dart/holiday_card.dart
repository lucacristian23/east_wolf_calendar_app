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
    final isDarkMode = theme.brightness == Brightness.dark;

    final sheetBackgroundColor =
        isDarkMode ? const Color(0xFF1C1C1E) : Colors.white;
    
    // Ensure color is non-null
    final inputFillColor = isDarkMode 
        ? const Color(0xFF2C2C2E) 
        : (Colors.grey[100] ?? Colors.grey); 
        
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final hintColor = isDarkMode ? Colors.white38 : Colors.grey;

    final startDayController =
        TextEditingController(text: holiday.startDate.day.toString());
    final startMonthController =
        TextEditingController(text: holiday.startDate.month.toString());
    final startYearController =
        TextEditingController(text: holiday.startDate.year.toString());

    final endDayController =
        TextEditingController(text: holiday.endDate.day.toString());
    final endMonthController =
        TextEditingController(text: holiday.endDate.month.toString());
    final endYearController =
        TextEditingController(text: holiday.endDate.year.toString());

    final reasonController = TextEditingController(text: holiday.reason);

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true, 
      backgroundColor: Colors.transparent,
      builder: (BuildContext dialogContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(dialogContext).viewInsets.bottom,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: sheetBackgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            // ⭐️ FIX: Increased bottom padding from 20 to 120 
            // This pushes the content UP so it clears the Floating Nav Bar
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header with Grab Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                // Title
                Text(
                  'Edit Holiday Request',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 20),

                // 2. Start Date Row
                Text(
                  'Start Date',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: textColor.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildStyledDateField(startDayController, 'DD',
                        inputFillColor, textColor, hintColor),
                    const SizedBox(width: 8),
                    _buildStyledDateField(startMonthController, 'MM',
                        inputFillColor, textColor, hintColor),
                    const SizedBox(width: 8),
                    _buildStyledDateField(startYearController, 'YYYY',
                        inputFillColor, textColor, hintColor,
                        flex: 2),
                  ],
                ),
                const SizedBox(height: 16),

                // 3. End Date Row
                Text(
                  'End Date',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: textColor.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildStyledDateField(endDayController, 'DD',
                        inputFillColor, textColor, hintColor),
                    const SizedBox(width: 8),
                    _buildStyledDateField(endMonthController, 'MM',
                        inputFillColor, textColor, hintColor),
                    const SizedBox(width: 8),
                    _buildStyledDateField(endYearController, 'YYYY',
                        inputFillColor, textColor, hintColor,
                        flex: 2),
                  ],
                ),
                const SizedBox(height: 16),

                // 4. Reason Input
                Text(
                  'Reason',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: textColor.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: reasonController,
                  maxLines: 2,
                  style: TextStyle(color: textColor),
                  decoration: InputDecoration(
                    hintText: 'Enter reason...',
                    hintStyle: TextStyle(color: hintColor),
                    filled: true,
                    fillColor: inputFillColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // 5. Action Buttons
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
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

                        if (start.isAfter(end)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Start date cannot be after end date.')),
                          );
                          return;
                        }

                        final today = DateTime.now();
                        if (start.isBefore(
                            DateTime(today.year, today.month, today.day))) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Start date cannot be in the past.')),
                          );
                          return;
                        }

                        int oldDuration = 0;
                        if (!(holiday.isReviewed && !holiday.isApproved)) {
                          oldDuration = holiday.endDate
                                  .difference(holiday.startDate)
                                  .inDays +
                              1;
                        }

                        final int totalDaysTaken = getTotalDays(context);
                        final int daysTakenByOthers = totalDaysTaken - oldDuration;
                        final int availableDays = 21 - daysTakenByOthers;
                        final int newDuration = end.difference(start).inDays + 1;

                        if (newDuration > availableDays) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(
                                    'Limit exceeded. You have $availableDays days available.')),
                          );
                          return;
                        }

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
                            SnackBar(
                                content: Text('Failed to update holiday: $e')),
                          );
                        }
                      }
                    },
                    child: const Text(
                      'Save Changes',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: Text(
                      'Cancel',
                      style: TextStyle(color: textColor.withOpacity(0.6)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStyledDateField(
    TextEditingController controller,
    String hint,
    Color fillColor,
    Color textColor,
    Color hintColor, {
    int flex = 1,
  }) {
    return Expanded(
      flex: flex,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: hintColor, fontWeight: FontWeight.normal),
          filled: true,
          fillColor: fillColor,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ... (Your previous build code here) ...
    // Note: The rest of the build method is unchanged from previous steps.
    // I'm including the card layout code here for completeness if you need it:
    
    final startStr =
        '${holiday.startDate.day}/${holiday.startDate.month}/${holiday.startDate.year}';
    final endStr =
        '${holiday.endDate.day}/${holiday.endDate.month}/${holiday.endDate.year}';

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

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

    if (!isFuture) {
      return cardContent;
    }

    return Slidable(
      key: ValueKey(holiday.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.4,
        children: [
          SlidableAction(
            onPressed: (_) => _showEditHolidayModal(context, holiday),
            backgroundColor: const Color(0xFFE9881F),
            foregroundColor: Colors.white,
            icon: Icons.edit,
          ),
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