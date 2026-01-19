// calendar_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/app/app.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:scrollable_clean_calendar/controllers/clean_calendar_controller.dart';
import 'package:east_wolf_calendar_app/components.dart/components.dart';


DateTime getLastDayOfMonth(DateTime date) {
  DateTime firstDayNextMonth = (date.month < 12)
      ? DateTime(date.year, date.month + 1, 1)
      : DateTime(date.year + 1, 1, 1);
  return firstDayNextMonth.subtract(const Duration(days: 1));
}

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
  TextEditingController reasonController = TextEditingController();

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
    // ⭐️ FIX: Allow the calendar to start from 10 years ago, matching _years list.
    _initialMinDate = DateTime(DateTime.now().year - 10, 1, 1);
    _initialYear = _initialMinDate.year;
    
    _currentMonth = DateTime.now();
    _calendarController = _createControllerForMonth(_currentMonth);

    _fetchHolidaysOnce();
  }

  @override
  void dispose() {
    reasonController.dispose();
    super.dispose();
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
          .where(
            (h) => h.endDate.isAfter(now) || h.endDate.isAtSameMomentAs(now),
          )
          .toList();
      final pastHolidays = holidays
          .where((h) => h.endDate.isBefore(now))
          .toList();

      if (mounted) {
        final dataCubit = context.read<DataCubit>();
        final pastDataCubit = context.read<PastDataCubit>();
        dataCubit.updateData(futureHolidays);
        pastDataCubit.updateData(pastHolidays);
      }

      debugPrint(
        '✅ Loaded ${futureHolidays.length} future holidays and '
        '${pastHolidays.length} past holidays.',
      );
    } catch (e) {
      debugPrint('❌ Error fetching holidays: $e');
    }
  }

  DateTime getLastDayOfYear(DateTime date) {
    return DateTime(date.year + 1, 1, 0);
  }

  // Helper Method 1
  bool _isDateInsideAnyHoliday(DateTime date, List<Holiday> allHolidays) {
    for (final h in allHolidays) {
      final start = DateTime(h.startDate.year, h.startDate.month, h.startDate.day);
      final end = DateTime(h.endDate.year, h.endDate.month, h.endDate.day);
      // Remove time info from date being checked
      final check = DateTime(date.year, date.month, date.day);

      if (!check.isBefore(start) && !check.isAfter(end)) return true;
    }
    return false;
  }

  // Helper Method 2
  bool _doesRangeOverlapAnyHoliday(
      DateTime start, DateTime end, List<Holiday> allHolidays) {
    final rangeStart = DateTime(start.year, start.month, start.day);
    final rangeEnd = DateTime(end.year, end.month, end.day);

    for (final h in allHolidays) {
      final hStart = DateTime(h.startDate.year, h.startDate.month, h.startDate.day);
      final hEnd = DateTime(h.endDate.year, h.endDate.month, h.endDate.day);

      // Check for overlap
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
        // Access cubits inside the callback to get fresh state
        final futureHolidays = context.read<DataCubit>().state;
        final pastHolidays = context.read<PastDataCubit>().state;
        final allHolidays = [...futureHolidays, ...pastHolidays];

        setState(() {
          // ⭐️ a) rgl de inlt - Prevent selecting past dates
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          if (date.isBefore(today)) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Cannot select dates in the past.')),
            );
            return;
          }

          if (firstSelectedDate != null && secondSelectedDate != null) {
            firstSelectedDate = null;
            secondSelectedDate = null;
            alreadySelected = false;
            return;
          }

          if (firstSelectedDate == null) {
            if (_isDateInsideAnyHoliday(date, allHolidays)) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('This day already contains a holiday.')),
              );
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
              return;
            }

            final start = firstSelectedDate!;
            final end = date;

            final rangeStart = start.isBefore(end) ? start : end;
            final rangeEnd = start.isAfter(end) ? start : end;

            if (_doesRangeOverlapAnyHoliday(rangeStart, rangeEnd, allHolidays)) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('The selected range overlaps an existing holiday. Selection cleared.')),
              );
              firstSelectedDate = null;
              secondSelectedDate = null;
              alreadySelected = false;
              return;
            }

            secondSelectedDate = date;
            alreadySelected = true;
            return;
          }

          if (date == firstSelectedDate || date == secondSelectedDate) {
            firstSelectedDate = null;
            secondSelectedDate = null;
            alreadySelected = false;
          }
        });
      },
      onRangeSelected: (firstDate, secondDate) {},
      weekdayStart: DateTime.monday,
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
        title: const Text(
          "Calendar",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          // New Theme Toggle Button (Login Style)
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Container(
              decoration: BoxDecoration(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                iconSize: 28,
                padding: const EdgeInsets.all(8),
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder: (child, animation) {
                    return RotationTransition(
                      turns: animation,
                      child: FadeTransition(opacity: animation, child: child),
                    );
                  },
                  child: isDarkMode
                      ? const Icon(
                          Icons.light_mode_rounded,
                          key: ValueKey('moonIcon'),
                          color: Colors.yellow,
                        )
                      : const Icon(
                          Icons.dark_mode_rounded,
                          key: ValueKey('sun'),
                          color: Colors.indigo,
                        ),
                ),
                onPressed: () {
                  context.read<ThemeCubit>().toggleTheme();
                },
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(
                left: 16.0,
                right: 16.0,
                bottom: 120.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 16),
                  // ⭐️ Replaced DropdownButtons with modern design
                  _YearSelector(
                    currentYear: _currentMonth.year,
                    years: _years,
                    onYearChanged: _updateCalendar,
                  ),
                  const SizedBox(height: 16),
                  BlocBuilder<DataCubit, List<Holiday>>(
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
                  const SizedBox(height: 16),
                  if (firstSelectedDate != null && secondSelectedDate != null) ...[
                    ReasonInput(controller: reasonController),
                    ConfirmButton(
                      firstSelectedDate: firstSelectedDate,
                      secondSelectedDate: secondSelectedDate,
                      reasonController: reasonController,
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Updated Floating HUD
          Positioned(
            left: 80, // Tighter width since fewer items
            right: 80,
            bottom: 32,
            child: Container(
              height: 60, // Decreased height
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(30), // Adjusted radius
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _HudButton(
                    icon: Icons.business_rounded,
                    onTap: () => context.pushNamed('officePresence'),
                  ),
                  _HudButton(
                    icon: Icons.person_rounded,
                    onTap: () => context.pushNamed(profileRouteName),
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

class _HudButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HudButton({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(35),
        child: Container(
          width: 50,
          height: 50,
          alignment: Alignment.center,
          child: Icon(
            icon,
            color: Colors.white,
            size: 26,
          ),
        ),
      ),
    );
  }
}

// ⭐️ NEW: Custom Profi Year Selector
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
    
    return Container(
      // ⭐️ Added fixed width to control width
      width: 150, 
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF2C2C2E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: isDarkMode ? Colors.white10 : Colors.grey.shade200,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: currentYear,
          isExpanded: true, // Allows button to take up the full container width
          icon: Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 24,
              color: theme.colorScheme.primary,
            ),
          ),
          isDense: true,
          dropdownColor: isDarkMode ? const Color(0xFF2C2C2E) : Colors.white,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
          borderRadius: BorderRadius.circular(12),
          items: years.map((year) {
            return DropdownMenuItem(
              value: year,
              child: Text("$year"),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) onYearChanged(val);
          },
        ),
      ),
    );
  }
}