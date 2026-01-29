import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/models/models.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:east_wolf_calendar_app/utils/functions/getTotalDays/get_total_days.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';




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

  void _showEditHolidayModal(BuildContext context, Holiday holiday) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: true, // Ensures it covers the bottom nav
      builder: (context) => _EditHolidaySheet(holiday: holiday),
    );
  }

  @override
  Widget build(BuildContext context) {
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

// -----------------------------------------------------------------------------
// INTERNAL EDIT SHEET WIDGET (Handles Logic + UI)
// -----------------------------------------------------------------------------
class _EditHolidaySheet extends StatefulWidget {
  final Holiday holiday;

  const _EditHolidaySheet({required this.holiday});

  @override
  State<_EditHolidaySheet> createState() => _EditHolidaySheetState();
}

class _EditHolidaySheetState extends State<_EditHolidaySheet> {
  // We keep controllers to maintain compatibility with your existing Cubit logic
  late TextEditingController startDayController;
  late TextEditingController startMonthController;
  late TextEditingController startYearController;
  
  late TextEditingController endDayController;
  late TextEditingController endMonthController;
  late TextEditingController endYearController;
  
  late TextEditingController reasonController;

  // State variables for the UI
  late DateTime _startDate;
  late DateTime _endDate;
  
  // Helpers for display
  final DateFormat _dateFormat = DateFormat('EEE, MMM d, yyyy');

  @override
  void initState() {
    super.initState();
    _startDate = widget.holiday.startDate;
    _endDate = widget.holiday.endDate;

    // Initialize controllers with current values
    startDayController = TextEditingController(text: _startDate.day.toString());
    startMonthController = TextEditingController(text: _startDate.month.toString());
    startYearController = TextEditingController(text: _startDate.year.toString());

    endDayController = TextEditingController(text: _endDate.day.toString());
    endMonthController = TextEditingController(text: _endDate.month.toString());
    endYearController = TextEditingController(text: _endDate.year.toString());

    reasonController = TextEditingController(text: widget.holiday.reason);
  }

  @override
  void dispose() {
    startDayController.dispose();
    startMonthController.dispose();
    startYearController.dispose();
    endDayController.dispose();
    endMonthController.dispose();
    endYearController.dispose();
    reasonController.dispose();
    super.dispose();
  }

  // ⭐️ Helper: Update Controllers when Date changes
  void _updateControllers(DateTime start, DateTime end) {
    setState(() {
      _startDate = start;
      _endDate = end;
    });

    startDayController.text = start.day.toString();
    startMonthController.text = start.month.toString();
    startYearController.text = start.year.toString();

    endDayController.text = end.day.toString();
    endMonthController.text = end.month.toString();
    endYearController.text = end.year.toString();
  }

  // ⭐️ Helper: Show Cupertino Date Picker
  void _pickDate(BuildContext context, {required bool isStart}) {
    // Dismiss keyboard
    FocusScope.of(context).unfocus();

    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 250,
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Column(
          children: [
            SizedBox(
              height: 190,
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: isStart ? _startDate : _endDate,
                // Optional: Constrain dates if needed
                minimumDate: DateTime(2020), 
                maximumDate: DateTime(2030),
                onDateTimeChanged: (val) {
                  if (isStart) {
                    _updateControllers(val, _endDate);
                  } else {
                    _updateControllers(_startDate, val);
                  }
                },
              ),
            ),
            CupertinoButton(
              child: const Text('Done'),
              onPressed: () => Navigator.of(context).pop(),
            )
          ],
        ),
      ),
    );
  }

  // ⭐️ Logic Helper from your original code
  int getTotalDays(BuildContext context) {
      final futureHolidays = context.read<DataCubit>().state;
      final pastHolidays = context.read<PastDataCubit>().state;
      final all = [...futureHolidays, ...pastHolidays];
      
      return all.fold(0, (sum, h) {
        if (h.isReviewed && !h.isApproved) return sum;
        return sum + h.endDate.difference(h.startDate).inDays + 1;
      });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    final sheetBackgroundColor = isDarkMode ? const Color(0xFF1C1C1E) : Colors.white;
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final hintColor = isDarkMode ? Colors.white38 : Colors.grey;
    final inputFillColor = isDarkMode ? const Color(0xFF2C2C2E) : (Colors.grey[100] ?? Colors.grey);

    return Container(
      padding: EdgeInsets.only(
        left: 20, 
        right: 20, 
        top: 12, 
        // Dynamic bottom padding for keyboard
        bottom: bottomPadding + 40 
      ),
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
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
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
            
            Text(
              'Edit Holiday Request',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 20),

            // Start Date Input (Clickable)
            Text('Start Date', style: TextStyle(fontWeight: FontWeight.w600, color: textColor.withOpacity(0.7))),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => _pickDate(context, isStart: true),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: inputFillColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _dateFormat.format(_startDate),
                      style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Icon(Icons.calendar_today_rounded, color: theme.primaryColor, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // End Date Input (Clickable)
            Text('End Date', style: TextStyle(fontWeight: FontWeight.w600, color: textColor.withOpacity(0.7))),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => _pickDate(context, isStart: false),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: inputFillColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _dateFormat.format(_endDate),
                      style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Icon(Icons.calendar_today_rounded, color: theme.primaryColor, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Reason Input
            Text('Reason', style: TextStyle(fontWeight: FontWeight.w600, color: textColor.withOpacity(0.7))),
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
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
            const SizedBox(height: 24),

            // Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                onPressed: () async {
                  // --- VALIDATION LOGIC ---
                  if (_startDate.isAfter(_endDate)) {
                    showInstantSnackBar(context, 'Start date cannot be after end date.', backgroundColor: Colors.yellow);
                    return;
                  }

                  final today = DateTime.now();
                  final todayZero = DateTime(today.year, today.month, today.day);
                  
                  if (_startDate.isBefore(todayZero)) {
                    showInstantSnackBar(context, 'Start date cannot be in the past.', backgroundColor: Colors.yellow);
                    return;
                  }

                  int oldDuration = 0;
                  // If existing holiday wasn't rejected, count its old duration to subtract
                  if (!(widget.holiday.isReviewed && !widget.holiday.isApproved)) {
                    oldDuration = widget.holiday.endDate.difference(widget.holiday.startDate).inDays + 1;
                  }

                  final int totalDaysTaken = getTotalDays(context);
                  final int daysTakenByOthers = totalDaysTaken - oldDuration;
                  final int availableDays = 21 - daysTakenByOthers;
                  final int newDuration = _endDate.difference(_startDate).inDays + 1;

                  if (newDuration > availableDays) {
                    showInstantSnackBar(context, 'Limit exceeded. You have $availableDays days available.', backgroundColor: Colors.yellow);
                    return;
                  }

                  // --- SAVE LOGIC ---
                  try {
                    final pastHolidays = context.read<PastDataCubit>().state;
                    
                    // Call your existing Cubit logic (it expects controllers, which we maintained)
                    final error = await context.read<DataCubit>().editHoliday(
                          originalHoliday: widget.holiday,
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
                        Navigator.pop(context); // Close sheet
                        showInstantSnackBar(context, 'Holiday updated successfully!', backgroundColor: Colors.green);
                      } else {
                        showInstantSnackBar(context, 'Error: $error', backgroundColor: Colors.red);
                      }
                    }
                  } catch (e) {
                    if (context.mounted) {
                      showInstantSnackBar(context, 'Failed to update holiday: $e', backgroundColor: Colors.red);
                    }
                  }
                },
                child: const Text('Save Changes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 12),
            
            // Cancel Button
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel', style: TextStyle(color: textColor.withOpacity(0.6))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}