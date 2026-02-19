// ENTIRE FILE — REPLACE YOURS WITH THIS

import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/confirmation%20dialog/confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HolidayCard extends StatefulWidget {
  final Holiday holiday;
  final void Function(Holiday) onDelete;
  final bool isFuture;
  final bool isPast;
  final bool isAdmin;

  const HolidayCard({
    super.key,
    required this.holiday,
    required this.onDelete,
    this.isFuture = true,
    this.isPast = false,
    this.isAdmin = false,
  });

  @override
  State<HolidayCard> createState() => _HolidayCardState();
}

class _HolidayCardState extends State<HolidayCard> {
  bool _isExpanded = false;

  // =========================
  // STATUS HELPERS
  // =========================

  bool get _isApproved =>
      widget.holiday.isReviewed && widget.holiday.isApproved;

  bool get _isRejected =>
      widget.holiday.isReviewed && !widget.holiday.isApproved;

  bool get _isPending =>
      !widget.holiday.isReviewed;

  // =========================
  // PERMISSIONS
  // =========================

  bool get _canExpand {
    if (widget.isPast && _isApproved) return false;
    if (widget.isPast && _isPending) return false;
    if (widget.isPast && _isRejected) return true;
    return true;
  }

  bool get _canEdit {
    if (widget.isPast) return false;
    return true;
  }

  bool get _canDelete {
    if (widget.isPast) return _isRejected;
    return true;
  }

  // =========================

  Future<void> _updateStatus(bool approved) async {
    try {
      await FirebaseFirestore.instance
          .collection('holidays')
          .doc(widget.holiday.id)
          .update({
        'isReviewed': true,
        'isApproved': approved,
      });

      if (mounted) {
        setState(() => _isExpanded = false);
        showInstantSnackBar(
          context,
          approved ? '✅ Holiday approved!' : '🚫 Holiday rejected!',
          backgroundColor: approved ? Colors.green : Colors.red,
        );
      }
    } catch (e) {
      if (mounted) {
        showInstantSnackBar(context, '❌ Error: $e',
            backgroundColor: Colors.red);
      }
    }
  }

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
    if (!_canExpand) return;

    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
print("Holiday: ${widget.holiday.id}");
print("isPast: ${widget.isPast}");
print("isApproved: $_isApproved");
print("canExpand: $_canExpand");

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

    final cardBackground =
        isDarkMode ? const Color(0xFF1E1E22) : Colors.white;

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
            color:
                Colors.black.withOpacity(isDarkMode ? 0.3 : 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Row(
              children: [
                _DateSquare(
                    date: widget.holiday.startDate,
                    isDarkMode: isDarkMode,
                    label: "START"),
                Expanded(
                  child: Center(
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: isDarkMode
                          ? Colors.white12
                          : Colors.grey[300],
                      size: 32,
                    ),
                  ),
                ),
                _DateSquare(
                    date: widget.holiday.endDate,
                    isDarkMode: isDarkMode,
                    label: "END"),
              ],
            ),
          ),
          GestureDetector(
            onTap: _toggleActions,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              width: double.infinity,
              height: _isExpanded ? 56 : 36,
              decoration: BoxDecoration(
                color: _isExpanded
                    ? const Color(0xFF2C2C2E)
                    : statusColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: _isExpanded
                  ? Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: _canEdit
                                ? () {
                                    if (widget.isAdmin) {
                                      _updateStatus(true);
                                    } else {
                                      _toggleActions();
                                      _showEditHolidayModal(context);
                                    }
                                  }
                                : null,
                            child: Opacity(
                              opacity: _canEdit ? 1.0 : 0.35,
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    widget.isAdmin
                                        ? Icons.check_circle
                                        : Icons.edit,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    widget.isAdmin
                                        ? "APPROVE"
                                        : "EDIT",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: _toggleActions,
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            width: 60,
                            height: double.infinity,
                            alignment: Alignment.center,
                            child: dragHandle,
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: _canDelete
                                ? () async {
                                    if (widget.isAdmin) {
                                      _updateStatus(false);
                                    } else {
                                      _toggleActions();
                                      final confirmed =
                                          await _showDeleteDialog(
                                              context);
                                      if (confirmed == true) {
                                        widget.onDelete(
                                            widget.holiday);
                                      }
                                    }
                                  }
                                : null,
                            child: Opacity(
                              opacity: _canDelete ? 1.0 : 0.35,
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    widget.isAdmin
                                        ? Icons.highlight_off
                                        : Icons.delete,
                                    color: Colors.redAccent,
                                    size: 20,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    widget.isAdmin
                                        ? "REJECT"
                                        : "DELETE",
                                    style: const TextStyle(
                                      color: Colors.redAccent,
                                      fontSize: 10,
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Stack(
                      alignment: Alignment.center,
                      children: [
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            Icon(statusIcon,
                                color: Colors.white, size: 16),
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
                        if (_canExpand && widget.isFuture)
                          Positioned(
                            bottom: 4,
                            child: Opacity(
                              opacity: 0.6,
                              child: dragHandle,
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

  Future<bool?> _showDeleteDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => ConfirmationDialog(
        title: 'Delete Time',
        message:
            'Are you sure you want to delete those days off?',
        confirmLabel: 'Delete',
        cancelLabel: 'Go Back',
        icon: Icons.delete_forever_rounded,
        confirmColor: Colors.redAccent,
        onConfirm: () =>
            Navigator.of(context).pop(true),
      ),
    );
  }
}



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

class _EditHolidaySheet extends StatefulWidget {
  final Holiday holiday;
  const _EditHolidaySheet({required this.holiday});
  @override
  State<_EditHolidaySheet> createState() => _EditHolidaySheetState();
}

class _EditHolidaySheetState extends State<_EditHolidaySheet> {
  late TextEditingController startDayController, startMonthController, startYearController;
  late TextEditingController endDayController, endMonthController, endYearController;
  late TextEditingController reasonController;
  late DateTime _startDate, _endDate;
  final DateFormat _dateFormat = DateFormat('EEE, MMM d, yyyy');
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _startDate = widget.holiday.startDate;
    _endDate = widget.holiday.endDate;
    
    // Initialize controllers with holiday data for the Cubit logic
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
    startDayController.dispose(); startMonthController.dispose(); startYearController.dispose();
    endDayController.dispose(); endMonthController.dispose(); endYearController.dispose();
    reasonController.dispose();
    super.dispose();
  }

  void _updateControllers(DateTime start, DateTime end) {
    setState(() { _startDate = start; _endDate = end; });
    startDayController.text = start.day.toString();
    startMonthController.text = start.month.toString();
    startYearController.text = start.year.toString();
    endDayController.text = end.day.toString();
    endMonthController.text = end.month.toString();
    endYearController.text = end.year.toString();
  }

  Future<void> _onSave() async {
    setState(() => _isLoading = true);
    
    // Using the logic from your DataCubit
    final dataCubit = context.read<DataCubit>();
    // Note: PastDataCubit is required for the day calculation check in editHoliday
    final pastHolidays = context.read<PastDataCubit>().state;

    final error = await dataCubit.editHoliday(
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

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      showInstantSnackBar(context, error, backgroundColor: Colors.red);
    } else {
      showInstantSnackBar(context, 'Holiday updated!', backgroundColor: Colors.green);
      Navigator.pop(context);
    }
  }

  void _pickDate(BuildContext context, {required bool isStart}) {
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
                onDateTimeChanged: (val) => isStart 
                  ? _updateControllers(val, _endDate) 
                  : _updateControllers(_startDate, val),
              ),
            ),
            CupertinoButton(child: const Text('Done'), onPressed: () => Navigator.pop(context))
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final inputFillColor = isDarkMode ? const Color(0xFF2C2C2E) : Colors.grey[100];

    return Container(
      padding: EdgeInsets.only(
        left: 20, 
        right: 20, 
        top: 12, 
        bottom: MediaQuery.of(context).viewInsets.bottom + 40
      ),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1C1C1E) : Colors.white, 
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24))
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 20),
          const Text('Edit Holiday Request', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _buildDateField('Start Date', _startDate, () => _pickDate(context, isStart: true), inputFillColor!, theme.primaryColor),
          const SizedBox(height: 16),
          _buildDateField('End Date', _endDate, () => _pickDate(context, isStart: false), inputFillColor, theme.primaryColor),
          const SizedBox(height: 16),
          TextField(
            controller: reasonController,
            decoration: InputDecoration(
              hintText: 'Reason', 
              filled: true, 
              fillColor: inputFillColor, 
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _isLoading ? null : _onSave,
              child: _isLoading 
                ? const CupertinoActivityIndicator(color: Colors.white)
                : const Text('Save Changes', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateField(String label, DateTime date, VoidCallback onTap, Color fill, Color primary) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(12)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_dateFormat.format(date), style: const TextStyle(fontWeight: FontWeight.bold)), 
            Icon(Icons.calendar_today, color: primary, size: 20)
          ],
        ),
      ),
    );
  }
}



