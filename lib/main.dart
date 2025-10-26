// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:scrollable_clean_calendar/controllers/clean_calendar_controller.dart';
// import 'package:scrollable_clean_calendar/scrollable_clean_calendar.dart';
// import 'package:scrollable_clean_calendar/utils/enums.dart';

// // Import your custom widgets
// import 'components.dart/custom_button.dart';

// void main() {
//   runApp(const MainApp());
// }

// // ------------------- Theme -------------------
// final appTheme = ThemeData(
//   colorScheme: const ColorScheme(
//     brightness: Brightness.light,
//     primary: Color.fromARGB(255, 0, 0, 0),
//     onPrimary: Colors.white,
//     secondary: Color(0xFF10B981),
//     onSecondary: Colors.white,
//     error: Color(0xFFEF4444),
//     onError: Colors.white,
//     surface: Colors.white,
//     onSurface: Color(0xFF1F2937),
//     outline: Color(0xFFE5E7EB),
//   ),
//   scaffoldBackgroundColor: const Color(0xFFF9FAFB),
//   textTheme: const TextTheme(
//     bodyLarge: TextStyle(color: Color(0xFF1F2937)),
//     bodyMedium: TextStyle(color: Color(0xFF6B7280)),
//   ),
//   elevatedButtonTheme: ElevatedButtonThemeData(
//     style: ElevatedButton.styleFrom(
//       backgroundColor: const Color(0xFF3B82F6),
//       foregroundColor: Colors.white,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.all(Radius.circular(12)),
//       ),
//       elevation: 2,
//     ),
//   ),
// );

// // ------------------- Main App -------------------
// class MainApp extends StatelessWidget {
//   const MainApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) => LoginCubit(),
//       child: MaterialApp.router(
//         routerConfig: _router,
//         debugShowCheckedModeBanner: false,
//         theme: appTheme,
//       ),
//     );
//   }
// }

// // ------------------- Login Cubit -------------------
// class LoginCubit extends Cubit<String> {
//   LoginCubit() : super('');

//   void emailChanged(String emailData) => emit(emailData);
// }

// // ------------------- Router -------------------
// final GoRouter _router = GoRouter(
//   initialLocation: '/',
//   routes: [
//     GoRoute(path: '/', builder: (context, state) => const LoginPage()),
//     GoRoute(path: '/calendarPage', builder: (context, state) => const CalendarPage()),
//   ],
// );

// // ------------------- Controllers -------------------
// final TextEditingController _controller = TextEditingController();

// // ------------------- Login Page -------------------
// class LoginPage extends StatelessWidget {
//   const LoginPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'EAST WOLF',
//           style: TextStyle(
//             fontSize: 36,
//             fontWeight: FontWeight.bold,
//             fontFamily: 'OpenSans',
//           ),
//         ),
//         centerTitle: true,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Form(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     'Enter your email',
//                     style: TextStyle(fontSize: 40, fontWeight: FontWeight.w600),
//                   ),
//                   const SizedBox(height: 30),
//                   const Text(
//                     'Email',
//                     style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
//                   ),
//                   const SizedBox(height: 8),
//                   TextFormField(
//                     controller: _controller,
//                     decoration: InputDecoration(
//                       hintText: 'Send',
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       filled: true,
//                       fillColor: const Color(0xFFF5F6FA),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 30),
//             Center(
//               child: ElevatedButton(
//                 onPressed: () {
//                   context.read<LoginCubit>().emailChanged(_controller.text);
//                   final email = context.read<LoginCubit>().state;

//                   showDialog(
//                     context: context,
//                     builder: (context) {
//                       return AlertDialog(
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(16),
//                         ),
//                         title: const Text(
//                           'Succes!',
//                           style: TextStyle(fontWeight: FontWeight.bold),
//                         ),
//                         content: Text('Email-ul introdus este:\n$email'),
//                         actions: [
//                           TextButton(
//                             onPressed: () {
//                               Navigator.of(context).pop();
//                               GoRouter.of(context).go('/calendarPage');
//                             },
//                             child: const Text('Continuă'),
//                           ),
//                         ],
//                       );
//                     },
//                   );
//                 },
//                 child: const Text('Submit'),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ------------------- Utility -------------------
// DateTime getLastDayOfMonth(DateTime date) {
//   DateTime firstDayNextMonth = (date.month < 12)
//       ? DateTime(date.year, date.month + 1, 1)
//       : DateTime(date.year + 1, 1, 1);
//   return firstDayNextMonth.subtract(const Duration(days: 1));
// }

// // ------------------- Calendar Page -------------------
// class CalendarPage extends StatefulWidget {
//   const CalendarPage({super.key});

//   @override
//   CalendarPageState createState() => CalendarPageState();
// }

// class CalendarPageState extends State<CalendarPage> {
//   late DateTime _currentMonth;
//   late CleanCalendarController _calendarController;

//   final List<int> _years =
//       List.generate(20, (index) => DateTime.now().year - 10 + index);
//   final List<int> _months = List.generate(12, (index) => index + 1);

//   @override
//   void initState() {
//     super.initState();
//     _currentMonth = DateTime.now();
//     _calendarController = CleanCalendarController(
//       minDate: DateTime.now(),
//       maxDate: getLastDayOfMonth(DateTime.now()),
//       onDayTapped: (date) {
//         print('Day tapped: $date');
//       },
//       onRangeSelected: (first, second) {
//         print('Range selected: $first -> $second');
//       },
//       onPreviousMinDateTapped: (date) {
//         print('Tapped before minDate: $date');
//       },
//       onAfterMaxDateTapped: (date) {
//         print('Tapped after maxDate: $date');
//       },
//       weekdayStart: DateTime.monday,
//     );
//   }

//   void _updateCalendar(int year, int month) {
//     setState(() {
//       _currentMonth = DateTime(year, month, 1);
//     });
//   }

//   void _previousMonth() {
//   setState(() {
//     _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
//     _calendarController.jumpToMonth(date: _currentMonth);
//   });
// }

// void _nextMonth() {
//   setState(() {
//     _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
//     _calendarController.jumpToMonth(date: _currentMonth);
//   });
// }



//   @override
// Widget build(BuildContext context) {
//   return Scaffold(
//     appBar: AppBar(
//       title: const Text("Calendar"),
//       actions: [
//         IconButton(
//           onPressed: () => _calendarController.clearSelectedDates(),
//           icon: const Icon(Icons.clear),
//         ),
//       ],
//     ),
//     body: Center(
//       child: LayoutBuilder(
//         builder: (context, constraints) {
//           final double maxCalendarHeight =
//               (constraints.maxHeight * 0.55).clamp(350, 450);

//           return SizedBox(
//             width: 350,
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.start,
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 // === Month & Year Dropdowns ===
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     // CustomDropdown widgets can go here
//                   ],
//                 ),

//                 // === Calendar ===
//                 SizedBox(
//                   height: maxCalendarHeight,
//                   width: double.infinity,
//                   child: Card(
//                     elevation: 3,
//                     margin: EdgeInsets.zero,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     child: Padding(
//                       padding: const EdgeInsets.all(8.0),
//                       child: ScrollableCleanCalendar(
//                         calendarController: _calendarController,
//                         layout: Layout.BEAUTY,
//                         calendarCrossAxisSpacing: 0,
//                       ),
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 20),

//                 // === Navigation Buttons ===
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceAround,
//                   children: [
//                     CustomButton(
//                       text: "Previous Month",
//                       onPressed: _previousMonth,
//                       width: 140,
//                     ),
//                     CustomButton(
//                       text: "Next Month",
//                       onPressed: _nextMonth,
//                       width: 140,
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ); // <-- closes SizedBox
//         }, // <-- closes builder
//       ),
//     ),
//   );
// }
// }









import 'package:east_wolf_calendar_app/data.dart/holidays_data.dart';
import 'package:east_wolf_calendar_app/models.dart/holidays.dart';
import 'package:east_wolf_calendar_app/pages/all_future_days_page.dart';
import 'package:east_wolf_calendar_app/pages/all_past_days_page.dart';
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
    return BlocProvider(
      create: (_) => LoginCubit(),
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

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/calendarPage', builder: (context, state) => const CalendarPage()),
    GoRoute(path: '/profilePage', builder: (context, state) => const ProfilePage()),
     GoRoute(path: '/allFutureDaysPage', builder: (context, state) => const AllFutureDaysPage()),
      GoRoute(path: '/allPastDaysPage', builder: (context, state) => const AllPastDaysPage()),
  ],
);

final TextEditingController _controller = TextEditingController();

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'EAST WOLF',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            fontFamily: 'OpenSans',
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Form(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Enter your email',
                    style: TextStyle(fontSize: 40, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'Email',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Send',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF5F6FA),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  context.read<LoginCubit>().emailChanged(_controller.text);
                  final email = context.read<LoginCubit>().state;

                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        title: const Text(
                          'Succes!',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        content: Text('Email-ul introdus este:\n$email'),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              GoRouter.of(context).go('/calendarPage');
                            },
                            child: const Text('Continuă'),
                          ),
                        ],
                      );
                    },
                  );
                },
                child: const Text('Submit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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
            child: ElevatedButton(
              onPressed: () {
                GoRouter.of(context).go('/profilePage');
              },
              child: const Text("Profile"),
            ),
          ),
        ],
      ),
      backgroundColor: Theme.of(context).primaryColor,
      automaticallyImplyLeading: false,
    ),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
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
                                ][month]}"),
                          ))
                      .toList(),
                  onChanged: (month) {
                    if (month != null) _updateCalendar(_currentMonth.year, month);
                  },
                ),
              ],
            ),

            const SizedBox(height: 10),

            // === Calendar with capped height ===
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final maxCalendarHeight =
                      (constraints.maxHeight * 0.55).clamp(350.0, 450.0);

                  return SizedBox(
                    width: double.infinity,
                    height: maxCalendarHeight,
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
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // === Prev/Next Buttons ===
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton(
                  onPressed: _previousMonth,
                  child: const Text("Previous Month"),
                ),
                ElevatedButton(
                  onPressed: _nextMonth,
                  child: const Text("Next Month"),
                ),
              ],
            ),

            // === Confirm Button (conditional) ===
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
    child: ElevatedButton(
      onPressed: () {
        final newHoliday = Holiday(
          startDate: firstSelectedDate!,
          endDate: secondSelectedDate!,
          reason: reasonController.text,
        );

        setState(() {
          holidays.add(newHoliday);
          firstSelectedDate = null;
          secondSelectedDate = null;
          reasonController.clear();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Holiday added!')),
        );
      },
      child: const Text("Confirm"),
    ),
  ),
]
          ],
        ),
      ),
    ),
  );
}



}
