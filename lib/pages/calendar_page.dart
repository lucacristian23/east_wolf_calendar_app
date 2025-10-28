// import 'package:east_wolf_calendar_app/components.dart/custom_button.dart';
// import 'package:east_wolf_calendar_app/models.dart/holidays.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:scrollable_clean_calendar/scrollable_clean_calendar.dart';
// import 'package:scrollable_clean_calendar/controllers/clean_calendar_controller.dart';
// import 'package:scrollable_clean_calendar/utils/enums.dart';
// import '../cubits/data_cubit.dart';


// DateTime getLastDayOfMonth(DateTime date) {
//   final firstDayNextMonth = (date.month < 12)
//       ? DateTime(date.year, date.month + 1, 1)
//       : DateTime(date.year + 1, 1, 1);
//   return firstDayNextMonth.subtract(const Duration(days: 1));
// }

// class CalendarPage extends StatefulWidget {
//   const CalendarPage({super.key});

//   @override
//   State<CalendarPage> createState() => _CalendarPageState();
// }

// class _CalendarPageState extends State<CalendarPage> {
//   late CleanCalendarController _calendarController;

//   DateTime? firstSelectedDate;
//   DateTime? secondSelectedDate;
//   final TextEditingController reasonController = TextEditingController();

//   final List<int> _years =
//       List.generate(20, (index) => DateTime.now().year - 10 + index);
//   final List<int> _months = List.generate(12, (index) => index + 1);
//   late DateTime _currentMonth;

//   @override
//   void initState() {
//     super.initState();
//     _currentMonth = DateTime.now();
//     _calendarController = CleanCalendarController(
//       minDate: DateTime.now(),
//       maxDate: getLastDayOfMonth(_currentMonth),
//       onDayTapped: (date) {
//         setState(() {
//           if (firstSelectedDate == null) {
//             firstSelectedDate = date;
//           } else if (secondSelectedDate == null) {
//             secondSelectedDate = date;
//           } else {
//             firstSelectedDate = secondSelectedDate;
//             secondSelectedDate = date;
//           }
//         });
//       },
//       weekdayStart: DateTime.monday,
//     );
//   }

//   @override
//   void dispose() {
//     reasonController.dispose();
//     super.dispose();
//   }

//   void _updateCalendar(int year, int month) {
//     setState(() {
//       _currentMonth = DateTime(year, month, 1);
//       _calendarController = CleanCalendarController(
//         minDate: DateTime.now(),
//         maxDate: getLastDayOfMonth(_currentMonth),
//         onDayTapped: (date) {
//           setState(() {
//             if (firstSelectedDate == null) {
//               firstSelectedDate = date;
//             } else if (secondSelectedDate == null) {
//               secondSelectedDate = date;
//             } else {
//               firstSelectedDate = secondSelectedDate;
//               secondSelectedDate = date;
//             }
//           });
//         },
//         weekdayStart: DateTime.monday,
//       );
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final screenHeight = MediaQuery.of(context).size.height;

//     return Scaffold(
//       appBar: AppBar(
//         title: Stack(
//           alignment: Alignment.center,
//           children: [
//             const Center(
//               child: Text(
//                 "Calendar",
//                 style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//               ),
//             ),
//             Positioned(
//               right: 0,
//               child: CustomButton(
//                 onPressed: () => GoRouter.of(context).go('/profilePage'),
//                 text: "Profile",
//                 width: 80,
//                 fontSize: 11,
//                 borderRadius: 22,
//               ),
//             ),
//           ],
//         ),
//         automaticallyImplyLeading: false,
//       ),
//       body: BlocBuilder<DataCubit, List<Holiday>>(
//         builder: (context, holidays) {
//           return Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 16.0),
//             child: Column(
//               children: [
//                 const SizedBox(height: 16),

//                 // === Month/Year selectors ===
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     DropdownButton<int>(
//                       value: _currentMonth.year,
//                       items: _years
//                           .map((year) => DropdownMenuItem(
//                                 value: year,
//                                 child: Text(year.toString()),
//                               ))
//                           .toList(),
//                       onChanged: (year) {
//                         if (year != null) {
//                           _updateCalendar(year, _currentMonth.month);
//                         }
//                       },
//                     ),
//                     const SizedBox(width: 10),
//                     DropdownButton<int>(
//                       value: _currentMonth.month,
//                       items: _months
//                           .map((month) => DropdownMenuItem(
//                                 value: month,
//                                 child: Text([
//                                   '',
//                                   'January',
//                                   'February',
//                                   'March',
//                                   'April',
//                                   'May',
//                                   'June',
//                                   'July',
//                                   'August',
//                                   'September',
//                                   'October',
//                                   'November',
//                                   'December'
//                                 ][month]),
//                               ))
//                           .toList(),
//                       onChanged: (month) {
//                         if (month != null) {
//                           _updateCalendar(_currentMonth.year, month);
//                         }
//                       },
//                     ),
//                   ],
//                 ),

//                 const SizedBox(height: 16),

//                 // === Calendar ===
//                 SizedBox(
//                   width: double.infinity,
//                   height: screenHeight * 0.52,
//                   child: Card(
//                     elevation: 3,
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(16)),
//                     child: Padding(
//                       padding: const EdgeInsets.all(8.0),
//                       child: ScrollableCleanCalendar(
//                         calendarController: _calendarController,
//                          layout: Layout.BEAUTY,
//   calendarCrossAxisSpacing: 0,
//                         daySelectedBackgroundColor:
//                             const Color(0xFF5A9BD8), // Medium sky blue
//                         daySelectedBackgroundColorBetween:
//                             const Color(0xFFB3D4F7), // Soft pastel blue
//                       ),
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 16),

//                 // === Navigation buttons ===
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceAround,
//                   children: [
//                    CustomButton(
//   onPressed: () {
//     int newMonth = _currentMonth.month - 1;
//     int newYear = _currentMonth.year;
//     if (newMonth < 1) {
//       newMonth = 12;
//       newYear -= 1;
//     }

//     setState(() {
//       _currentMonth = DateTime(newYear, newMonth, 1);
//       _calendarController = _createControllerForMonth(_currentMonth);
//     });
//   },
//   text: 'Previous Month',
// ),
// CustomButton(
//   onPressed: () {
//     int newMonth = _currentMonth.month + 1;
//     int newYear = _currentMonth.year;
//     if (newMonth > 12) {
//       newMonth = 1;
//       newYear += 1;
//     }

//     setState(() {
//       _currentMonth = DateTime(newYear, newMonth, 1);
//       _calendarController = _createControllerForMonth(_currentMonth);
//     });
//   },
//   text: 'Next Month',
// ),


//                   ],
//                 ),

//                 const SizedBox(height: 16),

//                 // === Confirmation section ===
//                 if (firstSelectedDate != null && secondSelectedDate != null)
//                   Padding(
//                     padding: const EdgeInsets.symmetric(vertical: 8),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Text(
//                           'Reason for days off',
//                           style: TextStyle(
//                               fontSize: 16, fontWeight: FontWeight.bold),
//                         ),
//                         const SizedBox(height: 6),
//                         Container(
//                           decoration: BoxDecoration(
//                             color: Colors.grey[200],
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           padding:
//                               const EdgeInsets.symmetric(horizontal: 12),
//                           child: TextField(
//                             controller: reasonController,
//                             decoration: const InputDecoration(
//                               border: InputBorder.none,
//                               hintText: 'Enter reason...',
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 12),
//                         CustomButton(
//                           onPressed: () {
//                             final newHoliday = Holiday(
//                               startDate: firstSelectedDate!,
//                               endDate: secondSelectedDate!,
//                               reason: reasonController.text,
//                             );

//                             context
//                                 .read<DataCubit>()
//                                 .addHoliday(newHoliday);

//                             setState(() {
//                               firstSelectedDate = null;
//                               secondSelectedDate = null;
//                               reasonController.clear();
//                             });

//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(
//                                   content: Text('Holiday added!')),
//                             );
//                           },
//                           text: 'Confirm',
//                         ),
//                       ],
//                     ),
//                   ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }




import 'package:east_wolf_calendar_app/components.dart/calendar.dart';
import 'package:east_wolf_calendar_app/components.dart/confirm_button.dart';
import 'package:east_wolf_calendar_app/components.dart/custom_button.dart';
import 'package:east_wolf_calendar_app/components.dart/dropdown_buttons.dart';
import 'package:east_wolf_calendar_app/components.dart/prev_and_next_buttons.dart';
import 'package:east_wolf_calendar_app/components.dart/reason_input.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:scrollable_clean_calendar/controllers/clean_calendar_controller.dart';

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

  DateTime? firstSelectedDate;
  DateTime? secondSelectedDate;
  TextEditingController reasonController = TextEditingController();

  final List<int> _months = List.generate(12, (index) => index + 1);
  late DateTime _initialMinDate;
  late int _initialYear;
  final List<int> _years = List.generate(20, (index) => DateTime.now().year - 10 + index);

  @override
  void initState() {
    super.initState();
    _initialMinDate = DateTime.now();
    _initialYear = _initialMinDate.year;
    _currentMonth = DateTime.now();
    _calendarController = _createControllerForMonth(_currentMonth);
  }

  @override
  void dispose() {
    reasonController.dispose();
    super.dispose();
  }

  DateTime getLastDayOfYear(DateTime date) {
    return DateTime(date.year + 1, 1, 0);
  }

  CleanCalendarController _createControllerForMonth(DateTime month) {
    DateTime effectiveMinDate;
    if (month.year > _initialYear) {
      effectiveMinDate = DateTime(month.year, 1, 1);
    } else {
      effectiveMinDate = _initialMinDate;
    }

    return CleanCalendarController(
      minDate: effectiveMinDate,
      maxDate: getLastDayOfYear(month),
      onDayTapped: (date) {
        setState(() {
          if (firstSelectedDate == null) {
            firstSelectedDate = date;
          } else if (secondSelectedDate == null) {
            secondSelectedDate = date;
          } else {
            firstSelectedDate = secondSelectedDate;
            secondSelectedDate = date;
          }
        });
      },
      onRangeSelected: (firstDate, secondDate) {},
      weekdayStart: DateTime.monday,
    );
  }

  void _updateCalendar(int year, int month) {
    setState(() {
      _currentMonth = DateTime(year, month, 1);
      _calendarController.jumpToMonth(date: _currentMonth);
      _calendarController = _createControllerForMonth(_currentMonth);
    });
  }

  void _previousMonth() {
    final now = DateTime.now();

    if (_currentMonth.year == now.year && _currentMonth.month <= now.month) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("You can’t go to a past month!"),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    int newMonth = _currentMonth.month - 1;
    int newYear = _currentMonth.year;

    if (newMonth < 1) {
      newMonth = 12;
      newYear -= 1;
    }

    if (newYear < now.year) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("You can’t go to a previous year!"),
          duration: Duration(seconds: 2),
        ),
      );
      return;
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

            DropdownButtons(
              currentMonth: _currentMonth,
              years: _years,
              months: _months,
              onUpdateCalendar: _updateCalendar,
            ),

            const SizedBox(height: 16),

            Calendar(calendarController: _calendarController),

            const SizedBox(height: 16),

            PrevAndNextButtons(
              previousMonth: _previousMonth,
              nextMonth: _nextMonth,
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
    );
  }
}
