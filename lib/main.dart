
import 'package:east_wolf_calendar_app/components.dart/custom_button.dart';
import 'package:east_wolf_calendar_app/models.dart/holidays.dart';
import 'package:east_wolf_calendar_app/pages/all_future_days_page.dart';
import 'package:east_wolf_calendar_app/pages/all_past_days_page.dart';
import 'package:east_wolf_calendar_app/pages/login_page.dart';
import 'package:east_wolf_calendar_app/pages/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:scrollable_clean_calendar/controllers/clean_calendar_controller.dart';
import 'package:scrollable_clean_calendar/scrollable_clean_calendar.dart';
import 'package:scrollable_clean_calendar/utils/enums.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
Widget build(BuildContext context) {
  return MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => LoginCubit(),
      ),
      BlocProvider(
        create: (_) => DataCubit(), // 
      ),
      BlocProvider(
        create: (_) => PastDataCubit(), // 
      ),
    ],
    child: MaterialApp.router(
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    ),
  );
}

}

class LoginCubit extends Cubit<String> {
  LoginCubit() : super('');

  void emailChanged(String emailData) => emit(emailData);
}


class DataCubit extends Cubit<List<Holiday>> {
  DataCubit()
      : super([
         
          Holiday(startDate: DateTime(2025, 11, 5), endDate: DateTime(2025, 11, 7)),
         
        ]);

  // Update the whole list
  void updateData(List<Holiday> data) => emit(data);

  // Add a new holiday
  void addHoliday(Holiday holiday) => emit([...state, holiday]);

  // Remove a holiday
  void removeHoliday(Holiday holiday) => emit(
        state.where((h) => h.startDate != holiday.startDate || h.endDate != holiday.endDate).toList(),
      );
}

class PastDataCubit extends Cubit<List<Holiday>> {
  PastDataCubit() : super([ Holiday(startDate: DateTime(2025, 8, 7), endDate: DateTime(2025, 8, 20)),
      Holiday(startDate: DateTime(2025, 7, 2), endDate: DateTime(2025, 7, 9)),
      Holiday(startDate: DateTime(2025, 5, 29), endDate: DateTime(2025, 6, 3)),]);

  void addHoliday(Holiday holiday) => emit([...state, holiday]);

  void removeHoliday(Holiday holiday) => emit(
        state.where((h) => h.startDate != holiday.startDate || h.endDate != holiday.endDate).toList(),
      );
}



final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) =>  LoginPage()),
    GoRoute(path: '/calendarPage', builder: (context, state) => const CalendarPage()),
    GoRoute(path: '/profilePage', builder: (context, state) => const ProfilePage()),
     GoRoute(path: '/allFutureDaysPage', builder: (context, state) => const AllFutureDaysPage()),
      GoRoute(path: '/allPastDaysPage', builder: (context, state) => const AllPastDaysPage()),
  ],
);





DateTime getLastDayOfMonth(DateTime date) {
  DateTime firstDayNextMonth = (date.month < 12)
      ? DateTime(date.year, date.month + 1, 1)
      : DateTime(date.year + 1, 1, 1);
  return firstDayNextMonth.subtract(const Duration(days: 1));
}

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  _CalendarPageState createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime _currentMonth;
  late CleanCalendarController _calendarController;
DateTime? firstSelectedDate;
DateTime? secondSelectedDate;

TextEditingController reasonController = TextEditingController();



  final List<int> _years =
      List.generate(20, (index) => DateTime.now().year - 10 + index);
  final List<int> _months = List.generate(12, (index) => index + 1);

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime.now();
    _calendarController = _createControllerForMonth(_currentMonth);
  }

@override
void dispose() {
  reasonController.dispose();
  super.dispose();
}



  CleanCalendarController _createControllerForMonth(DateTime month) {
  return CleanCalendarController(
    minDate: DateTime(month.year, month.month, 1),
    maxDate: getLastDayOfMonth(month),
    onDayTapped: (date) {
      setState(() {
        if (firstSelectedDate == null) {
          firstSelectedDate = date;
        } else if (secondSelectedDate == null) {
          secondSelectedDate = date;
        } else {
          // Replace oldest selection if both already exist
          firstSelectedDate = secondSelectedDate;
          secondSelectedDate = date;
        }
      });
    },
    onRangeSelected: (firstDate, secondDate) {
      // optional if you want range selection
    },
    weekdayStart: DateTime.monday,
  );
}


  void _updateCalendar(int year, int month) {
    setState(() {
      _currentMonth = DateTime(year, month, 1);
      _calendarController = _createControllerForMonth(_currentMonth);
    });
  }

  void _previousMonth() {
    int newMonth = _currentMonth.month - 1;
    int newYear = _currentMonth.year;
    if (newMonth < 1) {
      newMonth = 12;
      newYear -= 1;
    }
    _updateCalendar(newYear, newMonth);
  }

  void _nextMonth() {
    int newMonth = _currentMonth.month + 1;
    int newYear = _currentMonth.year;
    if (newMonth > 12) {
      newMonth = 1;
      newYear += 1;
    }
    _updateCalendar(newYear, newMonth);
  }

  
@override
Widget build(BuildContext context) {
  final screenHeight = MediaQuery.of(context).size.height;

  return Scaffold(
    appBar: AppBar(
      title: Stack(
        alignment: Alignment.center,
        children: [
          const Center(
            child: Text(
              "Calendar",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Positioned(
            right: 0,
            child: CustomButton(
              onPressed: () {
                GoRouter.of(context).go('/profilePage');
              },
              text: "Profile",
              width: 80,
              fontSize: 11,
              borderRadius: 22,
            ),
          ),
        ],
      ),
      automaticallyImplyLeading: false,
    ),
    body: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 16),

          // === Month/Year dropdowns ===
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              DropdownButton<int>(
                value: _currentMonth.year,
                items: _years
                    .map((year) => DropdownMenuItem(
                          value: year,
                          child: Text(year.toString()),
                        ))
                    .toList(),
                onChanged: (year) {
                  if (year != null) _updateCalendar(year, _currentMonth.month);
                },
              ),
              const SizedBox(width: 10),
              DropdownButton<int>(
                value: _currentMonth.month,
                items: _months
                    .map((month) => DropdownMenuItem(
                          value: month,
                          child: Text(
                            "$month - ${[
                              '',
                              'January',
                              'February',
                              'March',
                              'April',
                              'May',
                              'June',
                              'July',
                              'August',
                              'September',
                              'October',
                              'November',
                              'December'
                            ][month]}",
                          ),
                        ))
                    .toList(),
                onChanged: (month) {
                  if (month != null) _updateCalendar(_currentMonth.year, month);
                },
              ),
            ],
          ),

          const SizedBox(height: 16),

          // === Calendar with 60% screen height ===
          SizedBox(
            width: double.infinity,
            height: screenHeight * 0.52,
            child: Card(
              elevation: 3,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: ScrollableCleanCalendar(
                  calendarController: _calendarController,
                  layout: Layout.BEAUTY,
                 
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // === Prev/Next Buttons ===
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              CustomButton(
                onPressed: _previousMonth,
                text: 'Previous Month',
              ),
              CustomButton(
                onPressed: _nextMonth,
                text: 'Next Month',
              ),
            ],
          ),

          const SizedBox(height: 16),

          // === Confirm section (conditional) ===
          if (firstSelectedDate != null && secondSelectedDate != null) ...[
            // --- Reason input ---
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Reason for days off',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: TextField(
                      controller: reasonController,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Enter reason...',
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // --- Confirm button ---
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: CustomButton(
  onPressed: () {
    final newHoliday = Holiday(
      startDate: firstSelectedDate!,
      endDate: secondSelectedDate!,
      reason: reasonController.text,
    );

    // Add the new holiday to the cubit
    final dataCubit = context.read<DataCubit>();
    dataCubit.updateData([...dataCubit.state, newHoliday]);

    // Clear selection and input
    setState(() {
      firstSelectedDate = null;
      secondSelectedDate = null;
      reasonController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Holiday added!')),
    );
  },
  text: 'Confirm',
),

            ),
          ]
        ],
      ),
    ),
  );
}




}







