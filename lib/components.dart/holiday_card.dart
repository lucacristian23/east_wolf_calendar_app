import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/models/models.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';




class HolidayCard extends StatefulWidget {
  final Holiday holiday;
  final void Function(Holiday) onDelete;
  final bool isFuture;

  const HolidayCard({
    super.key,
    required this.holiday,
    required this.onDelete,
    this.isFuture = true,
  });

  @override
  State<HolidayCard> createState() => _HolidayCardState();
}

class _HolidayCardState extends State<HolidayCard> {
  bool _isExpanded = false;

  void _showEditHolidayModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: true,
      builder: (context) => _EditHolidaySheet(holiday: widget.holiday),
    );
  }

  void _toggleActions() {
    if (!widget.isFuture) return; 
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // --- 1. STATUS LOGIC ---
    String statusText;
    Color statusColor;
    IconData statusIcon;

    if (widget.holiday.isReviewed) {
      if (widget.holiday.isApproved) {
        statusText = "APPROVED";
        statusColor = const Color(0xFF00C853);
        statusIcon = Icons.check_circle_rounded;
      } else {
        statusText = "REJECTED";
        statusColor = const Color(0xFFD50000);
        statusIcon = Icons.cancel_rounded;
      }
    } else {
      statusText = "PENDING REVIEW";
      statusColor = const Color(0xFFFFAB00);
      statusIcon = Icons.hourglass_top_rounded;
    }

    final cardBackground = isDarkMode ? const Color(0xFF1E1E22) : Colors.white;

    // Handle (The little grey bar)
    final Widget dragHandle = Container(
      width: 36,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.4),
        borderRadius: BorderRadius.circular(2),
      ),
    );

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // --- TOP SECTION: DATES ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Row(
              children: [
                // LEFT SQUARE
                _DateSquare(
                  date: widget.holiday.startDate,
                  isDarkMode: isDarkMode,
                  label: "START",
                ),

                // MIDDLE (Arrow)
                Expanded(
                  child: Center(
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: isDarkMode ? Colors.white12 : Colors.grey[300],
                      size: 32,
                    ),
                  ),
                ),

                // RIGHT SQUARE
                _DateSquare(
                  date: widget.holiday.endDate,
                  isDarkMode: isDarkMode,
                  label: "END",
                ),
              ],
            ),
          ),

          // --- BOTTOM SECTION: EXPANDABLE HUD ---
          GestureDetector(
            onTap: _toggleActions,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              width: double.infinity,
              height: _isExpanded ? 56 : 36, // Taller when expanded
              decoration: BoxDecoration(
                color: _isExpanded ? const Color(0xFF2C2C2E) : statusColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: _isExpanded
                  ? Row(
                      children: [
                        // 1. EDIT BUTTON (Left Half)
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              _toggleActions();
                              _showEditHolidayModal(context);
                            },
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.edit, color: Colors.white, size: 20),
                                SizedBox(height: 2),
                                Text(
                                  "EDIT",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // 2. CENTER CLOSE HANDLE (Safe zone to close)
                        GestureDetector(
                          onTap: _toggleActions,
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            width: 60, // Wide tap target for closing
                            height: double.infinity,
                            alignment: Alignment.center,
                            child: dragHandle, // The visual handle
                          ),
                        ),

                        // 3. DELETE BUTTON (Right Half)
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              _toggleActions();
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
                                widget.onDelete(widget.holiday);
                              }
                            },
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.delete, color: Colors.redAccent, size: 20),
                                SizedBox(height: 2),
                                Text(
                                  "DELETE",
                                  style: TextStyle(
                                      color: Colors.redAccent,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : Stack(
                      alignment: Alignment.center,
                      children: [
                        // Status Text & Icon
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(statusIcon, color: Colors.white, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              statusText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 12,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                        
                        // Handle hint at bottom (Only if future)
                        if (widget.isFuture)
                          Positioned(
                            bottom: 4,
                            child: Opacity(
                              opacity: 0.6,
                              child: dragHandle, // Reusing the same handle widget
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// HELPER: DATE SQUARE WIDGET
// -----------------------------------------------------------------------------
class _DateSquare extends StatelessWidget {
  final DateTime date;
  final bool isDarkMode;
  final String label;

  const _DateSquare({
    required this.date,
    required this.isDarkMode,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final squareColor = isDarkMode ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7);
    
    return Container(
      width: 72, 
      height: 72,
      decoration: BoxDecoration(
        color: squareColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDarkMode ? Colors.white10 : Colors.black.withOpacity(0.05),
          width: 1,
        )
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            DateFormat('MMM').format(date).toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Colors.redAccent, 
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            DateFormat('d').format(date),
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: isDarkMode ? Colors.white : Colors.black87,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// INTERNAL EDIT SHEET WIDGET (Unchanged)
// -----------------------------------------------------------------------------
class _EditHolidaySheet extends StatefulWidget {
  final Holiday holiday;

  const _EditHolidaySheet({required this.holiday});

  @override
  State<_EditHolidaySheet> createState() => _EditHolidaySheetState();
}

class _EditHolidaySheetState extends State<_EditHolidaySheet> {
  late TextEditingController startDayController;
  late TextEditingController startMonthController;
  late TextEditingController startYearController;
  
  late TextEditingController endDayController;
  late TextEditingController endMonthController;
  late TextEditingController endYearController;
  
  late TextEditingController reasonController;

  late DateTime _startDate;
  late DateTime _endDate;
  final DateFormat _dateFormat = DateFormat('EEE, MMM d, yyyy');
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _startDate = widget.holiday.startDate;
    _endDate = widget.holiday.endDate;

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

  void _pickDate(BuildContext context, {required bool isStart}) {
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

            // Start Date Input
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

            // End Date Input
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
                onPressed: _isLoading ? null : () async {
                  if (_startDate.isAfter(_endDate)) {
                    Navigator.pop(context);
                    showInstantSnackBar(context, 'Start date cannot be after end date.', backgroundColor: Colors.yellow);
                    return;
                  }

                  final today = DateTime.now();
                  final todayZero = DateTime(today.year, today.month, today.day);
                  
                  if (_startDate.isBefore(todayZero)) {
                    Navigator.pop(context);
                    showInstantSnackBar(context, 'Start date cannot be in the past.', backgroundColor: Colors.yellow);
                    return;
                  }

                  int oldDuration = 0;
                  if (!(widget.holiday.isReviewed && !widget.holiday.isApproved)) {
                    oldDuration = widget.holiday.endDate.difference(widget.holiday.startDate).inDays + 1;
                  }

                  final int totalDaysTaken = getTotalDays(context);
                  final int daysTakenByOthers = totalDaysTaken - oldDuration;
                  final int availableDays = 21 - daysTakenByOthers;
                  final int newDuration = _endDate.difference(_startDate).inDays + 1;

                  if (newDuration > availableDays) {
                    Navigator.pop(context);
                    showInstantSnackBar(context, 'Limit exceeded. You have $availableDays days available.', backgroundColor: Colors.yellow);
                    return;
                  }

                  setState(() => _isLoading = true);
                  
                  try {
                    final pastHolidays = context.read<PastDataCubit>().state;
                    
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
                      Navigator.pop(context);
                      
                      if (error == null) {
                        showInstantSnackBar(context, 'Holiday updated successfully!', backgroundColor: Colors.green);
                      } else {
                        showInstantSnackBar(context, 'Error: $error', backgroundColor: Colors.red);
                      }
                    }
                  } catch (e) {
                    if (context.mounted) {
                      Navigator.pop(context);
                      showInstantSnackBar(context, 'Failed to update holiday: $e', backgroundColor: Colors.red);
                    }
                  }
                },
                child: _isLoading 
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Save Changes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 12),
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