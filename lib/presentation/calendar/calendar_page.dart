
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

  // final List<int> _months = List.generate(12, (index) => index + 1);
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
      // 1️⃣ Load holidays from Firestore
      final querySnapshot = await FirebaseFirestore.instance
          .collection('holidays')
          .where('userId', isEqualTo: userId)
          .get();

      // 2️⃣ Convert docs → Holiday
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

      // 3️⃣ Split into future + past holidays
      final now = DateTime.now();

      final futureHolidays = holidays
          .where(
            (h) => h.endDate.isAfter(now) || h.endDate.isAtSameMomentAs(now),
          )
          .toList();

      final pastHolidays = holidays
          .where((h) => h.endDate.isBefore(now))
          .toList();

      // 4️⃣ Update cubits
      final dataCubit = context.read<DataCubit>();
      final pastDataCubit = context.read<PastDataCubit>();

      dataCubit.updateData(futureHolidays);
      pastDataCubit.updateData(pastHolidays);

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

  CleanCalendarController _createControllerForMonth(DateTime month) {
    DateTime effectiveMinDate = (month.year > _initialYear)
        ? DateTime(month.year, 1, 1)
        : _initialMinDate;

    return CleanCalendarController(
      minDate: effectiveMinDate,
      maxDate: getLastDayOfYear(month),
      onDayTapped: (date) {
        setState(() {
          // Case 1: Third click → reset everything
          if (firstSelectedDate != null && secondSelectedDate != null) {
            firstSelectedDate = null;
            secondSelectedDate = null;
            alreadySelected = false;
            return;
          }

          // Case 2: First click → select first date
          if (firstSelectedDate == null) {
            firstSelectedDate = date;
            alreadySelected = true;

            return;
          }

          // Case 3: Second click
          if (secondSelectedDate == null) {
            // ✅ New behavior: if user taps the same date again → treat as one-day holiday
            if (date == firstSelectedDate) {
              secondSelectedDate = date;
              alreadySelected = true;

              return;
            }

            // Normal second-day selection
            secondSelectedDate = date;
            alreadySelected = true;

            return;
          }

          // Case 4: Deselecting a date manually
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
        automaticallyImplyLeading: false, // We provide our own leading

        // ⭐️ 1. Theme Toggle on the LEFT (Leading)
        leading: IconButton(
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (child, animation) {
              return FadeTransition(opacity: animation, child: child);
            },
            child: isDarkMode
                ? const Icon(
                    Icons.light_mode_outlined,
                    key: ValueKey('moonIcon'),
                  )
                : const Icon(
                    Icons.dark_mode_outlined,
                    key: ValueKey('sun'),
                  ),
          ),
          onPressed: () {
            context.read<ThemeCubit>().toggleTheme();
          },
        ),

        // ⭐️ 2. Standard Title
        title: const Text(
          "Calendar",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),

        // ⭐️ 3. Profile Button on the RIGHT (Actions)
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: CustomButton(
                onPressed: () => context.pushNamed(profileRouteName),
                width: 80,
                borderRadius: 22,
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

            // Listen to both future and past holiday cubits
            BlocBuilder<DataCubit, List<Holiday>>(
              builder: (context, futureHolidays) {
                return BlocBuilder<PastDataCubit, List<Holiday>>(
                  builder: (context, pastHolidays) {
                    // Combine both lists
                    final allHolidays = [...futureHolidays, ...pastHolidays];

                    // ⭐️ 4. Force Calendar Text Color to WHITE in Dark Mode
                    // We wrap the Calendar in a Theme that overrides text styles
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
            // PrevAndNextButtons(
            //   previousMonth: _previousMonth,
            //   nextMonth: _nextMonth,
            // ),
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