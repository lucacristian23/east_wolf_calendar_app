// calendar_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scrollable_clean_calendar/controllers/clean_calendar_controller.dart';
import 'package:scrollable_clean_calendar/models/day_values_model.dart';
import 'package:scrollable_clean_calendar/scrollable_clean_calendar.dart';
import 'package:east_wolf_calendar_app/components.dart/components.dart';

// -----------------------------------------------------------------------------
// MAIN PAGE: CALENDAR PAGE
// -----------------------------------------------------------------------------
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  CalendarPageState createState() => CalendarPageState();
}

class CalendarPageState extends State<CalendarPage> {
  late DateTime _currentMonth;
  late CleanCalendarController _calendarController;

  bool alreadySelected = false;
  DateTime? firstSelectedDate;
  DateTime? secondSelectedDate;

  late DateTime _initialMinDate;
  late int _initialYear;
  final List<int> _years = List.generate(
    20,
    (index) => DateTime.now().year - 10 + index,
  );

  bool _holidaysLoaded = false;

  @override
  void initState() {
    super.initState();
    _initialMinDate = DateTime(DateTime.now().year - 10, 1, 1);
    _initialYear = _initialMinDate.year;

    _currentMonth = DateTime.now();
    _calendarController = _createControllerForMonth(_currentMonth);

    _fetchHolidaysOnce();
  }

  Future<void> _fetchHolidaysOnce() async {
    if (!mounted || _holidaysLoaded) return;
    _holidaysLoaded = true;

    final user = context.read<LoginCubit>().state.user;
    final userId = user?.uid;
    if (userId == null) return;

    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('holidays')
          .where('userId', isEqualTo: userId)
          .get();

      final holidays = querySnapshot.docs.map((doc) {
        final data = doc.data();
        return Holiday(
          id: doc.id,
          startDate: DateTime.parse(data['startDate']),
          endDate: DateTime.parse(data['endDate']),
          reason: data['reason'],
          isReviewed: data['isReviewed'] ?? false,
          isApproved: data['isApproved'] ?? false,
        );
      }).toList();

      final now = DateTime.now();
      final futureHolidays = holidays
          .where((h) => h.endDate.isAfter(now) || h.endDate.isAtSameMomentAs(now))
          .toList();
      final pastHolidays = holidays
          .where((h) => h.endDate.isBefore(now))
          .toList();

      if (mounted) {
        context.read<DataCubit>().updateData(futureHolidays);
        context.read<PastDataCubit>().updateData(pastHolidays);
      }
    } catch (e) {
      debugPrint('❌ Error fetching holidays: $e');
    }
  }

  DateTime getLastDayOfYear(DateTime date) {
    return DateTime(date.year + 1, 1, 0);
  }

  bool _isDateInsideAnyHoliday(DateTime date, List<Holiday> allHolidays) {
    for (final h in allHolidays) {
      final start = DateTime(h.startDate.year, h.startDate.month, h.startDate.day);
      final end = DateTime(h.endDate.year, h.endDate.month, h.endDate.day);
      final check = DateTime(date.year, date.month, date.day);
      if (!check.isBefore(start) && !check.isAfter(end)) return true;
    }
    return false;
  }

  bool _doesRangeOverlapAnyHoliday(
      DateTime start, DateTime end, List<Holiday> allHolidays) {
    final rangeStart = DateTime(start.year, start.month, start.day);
    final rangeEnd = DateTime(end.year, end.month, end.day);
    for (final h in allHolidays) {
      final hStart = DateTime(h.startDate.year, h.startDate.month, h.startDate.day);
      final hEnd = DateTime(h.endDate.year, h.endDate.month, h.endDate.day);
      if (!(rangeEnd.isBefore(hStart) || rangeStart.isAfter(hEnd))) return true;
    }
    return false;
  }

  CleanCalendarController _createControllerForMonth(DateTime month) {
    DateTime effectiveMinDate = (month.year > _initialYear)
        ? DateTime(month.year, 1, 1)
        : _initialMinDate;

    return CleanCalendarController(
      minDate: effectiveMinDate,
      maxDate: getLastDayOfYear(month),
      onDayTapped: (date) {
        final futureHolidays = context.read<DataCubit>().state;
        final pastHolidays = context.read<PastDataCubit>().state;
        final allHolidays = [...futureHolidays, ...pastHolidays];

        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);

        if (date.isBefore(today)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cannot select dates in the past.'),
              backgroundColor: Color.fromARGB(255, 115, 7, 216),
            ),
          );
          return;
        }

        bool shouldOpenSheet = false;

        setState(() {
          if (firstSelectedDate != null && secondSelectedDate != null) {
            firstSelectedDate = null;
            secondSelectedDate = null;
            alreadySelected = false;
          }

          if (firstSelectedDate == null) {
            if (_isDateInsideAnyHoliday(date, allHolidays)) {
              return; 
            }
            firstSelectedDate = date;
            alreadySelected = true;
            return;
          }

          if (secondSelectedDate == null) {
            if (date == firstSelectedDate) {
              secondSelectedDate = date;
              alreadySelected = true;
              shouldOpenSheet = true;
              return;
            }

            final start = firstSelectedDate!;
            final end = date;
            final rangeStart = start.isBefore(end) ? start : end;
            final rangeEnd = start.isAfter(end) ? start : end;

            if (_doesRangeOverlapAnyHoliday(rangeStart, rangeEnd, allHolidays)) {
               ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Overlaps existing holiday. Selection cleared.')),
              );
              firstSelectedDate = null;
              secondSelectedDate = null;
              alreadySelected = false;
              return;
            }

            firstSelectedDate = rangeStart;
            secondSelectedDate = rangeEnd;
            alreadySelected = true;
            shouldOpenSheet = true;
            return;
          }
        });

        if (shouldOpenSheet) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showBottomSheet();
          });
        }
      },
      onRangeSelected: (firstDate, secondDate) {},
      weekdayStart: DateTime.monday,
    );
  }

  void _showBottomSheet() {
    if (firstSelectedDate == null || secondSelectedDate == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: true, 
      builder: (context) => HolidayRequestSheet(
        firstDate: firstSelectedDate!,
        secondDate: secondSelectedDate!,
        onSuccess: () {
          setState(() {
            firstSelectedDate = null;
            secondSelectedDate = null;
            alreadySelected = false;
          });
        },
      ),
    );
  }

  void _updateCalendar(int year) {
    setState(() {
      _currentMonth = DateTime(year, _currentMonth.month, 1);
      _calendarController.jumpToMonth(date: _currentMonth);
      _calendarController = _createControllerForMonth(_currentMonth);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        // ⭐️ Symmetrical Leading: Year Selector
        leadingWidth: 100, 
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: _YearSelector(
              currentYear: _currentMonth.year,
              years: _years,
              onYearChanged: _updateCalendar,
            ),
          ),
        ),
        title: const Text(
          "Calendar",
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        // ⭐️ Symmetrical Action: Theme Toggle
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: IconButton(
                constraints: const BoxConstraints(),
                iconSize: 16,
                padding: EdgeInsets.zero,
                splashRadius: 18,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder: (child, animation) {
                    return RotationTransition(
                      turns: animation,
                      child: FadeTransition(opacity: animation, child: child),
                    );
                  },
                  child: isDarkMode
                      ? const Icon(Icons.light_mode_rounded, key: ValueKey('moonIcon'), color: Colors.yellow)
                      : const Icon(Icons.dark_mode_rounded, key: ValueKey('sun'), color: Colors.indigo),
                ),
                onPressed: () {
                  context.read<ThemeCubit>().toggleTheme();
                },
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const _WeekdaysHeader(),
          Expanded(
            child: BlocBuilder<DataCubit, List<Holiday>>(
              builder: (context, futureHolidays) {
                return BlocBuilder<PastDataCubit, List<Holiday>>(
                  builder: (context, pastHolidays) {
                    final allHolidays = [...futureHolidays, ...pastHolidays];

                    return Theme(
                      data: theme.copyWith(
                        textTheme: theme.textTheme.apply(
                          bodyColor: isDarkMode ? Colors.white : Colors.black,
                          displayColor: isDarkMode ? Colors.white : Colors.black,
                        ),
                      ),
                      child: Calendar(
                        calendarController: _calendarController,
                        holidays: allHolidays,
                        firstSelectedDate: firstSelectedDate,
                        secondSelectedDate: secondSelectedDate,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// REFINED YEAR SELECTOR: Clean & Transparent
// -----------------------------------------------------------------------------
class _YearSelector extends StatelessWidget {
  final int currentYear;
  final List<int> years;
  final ValueChanged<int> onYearChanged;

  const _YearSelector({
    required this.currentYear,
    required this.years,
    required this.onYearChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: () => _showYearPicker(context, isDarkMode),
      borderRadius: BorderRadius.circular(8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            currentYear.toString(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(width: 4), 
          Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 20,
            color: theme.colorScheme.primary,
          ),
        ],
      ),
    );
  }

  void _showYearPicker(BuildContext context, bool isDarkMode) {
    final int initialIndex = years.indexOf(currentYear);
    final int safeIndex = initialIndex != -1 ? initialIndex : 0;

    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 250,
        color: isDarkMode ? const Color(0xFF1C1C1E) : Colors.white,
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: isDarkMode ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7),
                border: Border(
                  bottom: BorderSide(
                    color: isDarkMode ? Colors.white10 : Colors.grey.shade300,
                    width: 0.5,
                  ),
                ),
              ),
              height: 50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CupertinoButton(
                    child: const Text('Done'),
                    onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
                  )
                ],
              ),
            ),
            Expanded(
              child: CupertinoPicker(
                backgroundColor: isDarkMode ? const Color(0xFF1C1C1E) : Colors.white,
                itemExtent: 32,
                scrollController: FixedExtentScrollController(initialItem: safeIndex),
                onSelectedItemChanged: (index) {
                  final selectedYear = years[index];
                  final currentRealYear = DateTime.now().year;

                  if (selectedYear < currentRealYear) {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("You can't select a year in the past!"),
                        duration: Duration(seconds: 1),
                      ),
                    );
                    return;
                  }
                  onYearChanged(selectedYear);
                },
                children: years.map((year) => Center(
                  child: Text(
                    year.toString(),
                    style: TextStyle(
                      color: isDarkMode ? Colors.white : Colors.black,
                      fontSize: 18,
                    ),
                  ),
                )).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// WIDGET 2: HOLIDAY REQUEST SHEET
// -----------------------------------------------------------------------------
class HolidayRequestSheet extends StatefulWidget {
  final DateTime firstDate;
  final DateTime secondDate;
  final VoidCallback onSuccess;

  const HolidayRequestSheet({
    super.key,
    required this.firstDate,
    required this.secondDate,
    required this.onSuccess,
  });

  @override
  State<HolidayRequestSheet> createState() => _HolidayRequestSheetState();
}

class _HolidayRequestSheetState extends State<HolidayRequestSheet> {
  final TextEditingController _reasonController = TextEditingController();

  int _getTotalDays(List<Holiday> holidays) {
    return holidays.fold(0, (sum, h) {
      if (h.isReviewed && !h.isApproved) return sum;
      return sum + h.endDate.difference(h.startDate).inDays + 1;
    });
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.only(
        left: 16, 
        right: 16, 
        top: 16, 
        bottom: bottomPadding + 24
      ),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1C1C1E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.grey[700] : Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Request Time Off',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            '${widget.firstDate.day}/${widget.firstDate.month} - ${widget.secondDate.day}/${widget.secondDate.month}',
            style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          const Text(
            'Reason',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _reasonController,
            maxLines: 4,
            maxLength: 200,
            style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
            decoration: InputDecoration(
              hintText: 'Enter reason...',
              hintStyle: TextStyle(color: Colors.grey[500]),
              filled: true,
              fillColor: isDarkMode ? Colors.grey[800] : Colors.grey[200],
              contentPadding: const EdgeInsets.all(16),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: theme.primaryColor, width: 2.0),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                if (_reasonController.text.trim().isEmpty) {
                  Navigator.pop(context); 
                  showInstantSnackBar(context, 'Please enter a reason.', backgroundColor: Colors.orange);
                  return;
                }
                final dataCubit = context.read<DataCubit>();
                final totalTakenDays = _getTotalDays(dataCubit.state) + _getTotalDays(context.read<PastDataCubit>().state);
                final requestedDays = widget.secondDate.difference(widget.firstDate).inDays + 1;
                final remainingDays = 21 - totalTakenDays;

                if (requestedDays > remainingDays) {
                  Navigator.pop(context); 
                  showInstantSnackBar(context, "Cannot request $requestedDays days. Only $remainingDays left.", backgroundColor: Colors.red);
                  return;
                }
                final error = await dataCubit.addHoliday(
                  startDate: widget.firstDate,
                  endDate: widget.secondDate,
                  reason: _reasonController.text.trim(),
                );
                if (!context.mounted) return;
                Navigator.pop(context); 
                if (error != null) {
                   showInstantSnackBar(context, error, backgroundColor: Colors.red);
                } else {
                  widget.onSuccess(); 
                  showInstantSnackBar(context, "Holiday added!", backgroundColor: Colors.green);
                }
              },
              child: const Text('Confirm Request', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekdaysHeader extends StatelessWidget {
  const _WeekdaysHeader();
  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8), 
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: weekdays.map((day) => Expanded(
          child: Center(
            child: Text(
              day,
              style: TextStyle(
                color: (day == 'S') ? (isDarkMode ? Colors.grey[400] : Colors.grey[600]) : (isDarkMode ? Colors.white : Colors.black87),
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        )).toList(),
      ),
    );
  }
}