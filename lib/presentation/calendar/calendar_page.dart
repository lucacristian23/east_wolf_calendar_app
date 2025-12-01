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
    _initialMinDate = DateTime.now();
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
          .where((h) => h.endDate.isAfter(now) || h.endDate.isAtSameMomentAs(now))
          .toList();

      final pastHolidays = holidays.where((h) => h.endDate.isBefore(now)).toList();

      final dataCubit = context.read<DataCubit>();
      final pastDataCubit = context.read<PastDataCubit>();

      dataCubit.updateData(futureHolidays);
      pastDataCubit.updateData(pastHolidays);

      debugPrint(
        '✅ Loaded ${futureHolidays.length} future holidays and ${pastHolidays.length} past holidays.',
      );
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
      if (!date.isBefore(start) && !date.isAfter(end)) return true;
    }
    return false;
  }

  bool _doesRangeOverlapAnyHoliday(DateTime start, DateTime end, List<Holiday> allHolidays) {
    for (final h in allHolidays) {
      final hStart = DateTime(h.startDate.year, h.startDate.month, h.startDate.day);
      final hEnd = DateTime(h.endDate.year, h.endDate.month, h.endDate.day);
      if (!(end.isBefore(hStart) || start.isAfter(hEnd))) return true;
    }
    return false;
  }

  CleanCalendarController _createControllerForMonth(DateTime month) {
    DateTime effectiveMinDate = (month.year > _initialYear) ? DateTime(month.year, 1, 1) : _initialMinDate;

    return CleanCalendarController(
      minDate: effectiveMinDate,
      maxDate: getLastDayOfYear(month),
      onDayTapped: (date) {
        final futureHolidays = context.read<DataCubit>().state;
        final pastHolidays = context.read<PastDataCubit>().state;
        final allHolidays = [...futureHolidays, ...pastHolidays];

        setState(() {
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
        automaticallyImplyLeading: false, // We customize the leading area
        
        // ⭐️ 1. Leading Width: Increased to fit two buttons
        leadingWidth: 100, 
      
        leading: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // Theme Toggle Button
            IconButton(
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (child, animation) {
                  return FadeTransition(opacity: animation, child: child);
                },
                child: isDarkMode
                    ? const Icon(
                        Icons.light_mode_outlined,
                        key: ValueKey('moonIcon'),
                        size: 24,
                      )
                    : const Icon(
                        Icons.dark_mode_outlined,
                        key: ValueKey('sun'),
                        size: 24,
                      ),
              ),
              onPressed: () {
                context.read<ThemeCubit>().toggleTheme();
              },
            ),
            
            // Office Presence Button (Smaller)
            SizedBox(
              width: 40, 
              height: 40,
              child: CustomButton(
                onPressed: () {
                  // Ensure route name matches your router setup
                  // If you have a constant 'officePresenceName', use it here
                  context.pushNamed('officePresence'); 
                },
                width: 40,
                borderRadius: 20, // Circular/Pill
                child: const Icon(
                  Icons.meeting_room_outlined,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),

        // ⭐️ 2. Title
        title: const Text(
          "Calendar",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),

        // ⭐️ 3. Profile Button (Smaller)
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: SizedBox(
              width: 40,
              height: 40,
              child: CustomButton(
                onPressed: () => context.pushNamed(profileRouteName),
                width: 40,
                borderRadius: 20,
                child: const Icon(
                  Icons.person_outline,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 16),
            DropdownButtons(
              currentMonth: _currentMonth,
              years: _years,
              onUpdateCalendar: _updateCalendar,
              width: 150,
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
    );
  }
}
