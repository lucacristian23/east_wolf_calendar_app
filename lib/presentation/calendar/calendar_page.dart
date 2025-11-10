
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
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
  final List<int> _years =
      List.generate(20, (index) => DateTime.now().year - 10 + index);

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
  if (_holidaysLoaded) return;
  _holidaysLoaded = true;

  final user = context.read<LoginCubit>().state.userData as User?;
  final userId = user?.$id;
  if (userId == null) return;

  try {
    final databases = Databases(client);
    final result = await databases.listDocuments(
      databaseId: Environment.databaseId,
      collectionId: Environment.collectionId,
      queries: [Query.equal('userId', userId)],
    );

    // Map Appwrite documents to Holiday models
    final holidays = result.documents.map((doc) {
      return Holiday(
        startDate: DateTime.parse(doc.data['startDate']),
        endDate: DateTime.parse(doc.data['endDate']),
        reason: doc.data['reason'],
        id: doc.$id,
        isReviewed: doc.data['isReviewed'] ?? false,
        isApproved: doc.data['isApproved'] ?? false,
      );
    }).toList();

    // Separate holidays into future and past
    // final now = DateTime.now();
    final now = DateTime(2026, 1, 1);

    final futureHolidays = holidays
        .where((h) => h.endDate.isAfter(now) || h.endDate.isAtSameMomentAs(now))
        .toList();

    final pastHolidays = holidays
        .where((h) => h.endDate.isBefore(now))
        .toList();

    // Update both cubits
    final dataCubit = context.read<DataCubit>();
    final pastDataCubit = context.read<PastDataCubit>();

    dataCubit.updateData(futureHolidays);
    pastDataCubit.updateData(pastHolidays);
// final pastList = pastDataCubit.state;
// debugPrint('--- Past Holidays ---');
// for (var h in pastList) {
//   debugPrint(
//       'Holiday: ${h.startDate.toIso8601String()} - ${h.endDate.toIso8601String()}, Reason: ${h.reason}');
// }
// debugPrint('--- End of Past Holidays ---');
    debugPrint('✅ Loaded ${futureHolidays.length} future holidays and ${pastHolidays.length} past holidays.');

  } catch (e) {
    debugPrint('❌ Error fetching holidays: $e');
  }
}


  DateTime getLastDayOfYear(DateTime date) {
    return DateTime(date.year + 1, 1, 0);
  }

  CleanCalendarController _createControllerForMonth(DateTime month) {
    DateTime effectiveMinDate =
        (month.year > _initialYear) ? DateTime(month.year, 1, 1) : _initialMinDate;

    return CleanCalendarController(
      minDate: effectiveMinDate,
      maxDate: getLastDayOfYear(month),
      onDayTapped: (date) {
       setState(() {
  // Case 1: Third click → reset everything
  if (firstSelectedDate != null && secondSelectedDate != null) {
  

    // Optional: debug print holidays
    // final holidays = context.read<DataCubit>().state;
    // for (var holiday in holidays) {
    //   print('Holiday: ${holiday.startDate} - ${holiday.endDate}, Reason: ${holiday.reason}');
    // }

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


  // void _previousMonth() {
  //   final now = DateTime.now();
  //   if (_currentMonth.year == now.year && _currentMonth.month <= now.month) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text("You can’t go to a past month!"),
  //         duration: Duration(seconds: 2),
  //       ),
  //     );
  //     return;
  //   }

  //   int newMonth = _currentMonth.month - 1;
  //   int newYear = _currentMonth.year;
  //   if (newMonth < 1) {
  //     newMonth = 12;
  //     newYear -= 1;
  //   }
  //   if (newYear < now.year) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text("You can’t go to a previous year!"),
  //         duration: Duration(seconds: 2),
  //       ),
  //     );
  //     return;
  //   }

  //   _updateCalendar(newYear, newMonth);
  // }

  // void _nextMonth() {
  //   int newMonth = _currentMonth.month + 1;
  //   int newYear = _currentMonth.year;
  //   if (newMonth > 12) {
  //     newMonth = 1;
  //     newYear += 1;
  //   }
  //   _updateCalendar(newYear, newMonth);
  // }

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
                onPressed: () => context.pushNamed(profileRouteName),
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
  onUpdateCalendar: _updateCalendar,
  width: 150, // customize width
),
            const SizedBox(height: 16),
            BlocBuilder<DataCubit, List<Holiday>>(
              builder: (context, holidays) {
                return Calendar(
                  calendarController: _calendarController,
                  holidays: holidays,
                  firstSelectedDate: firstSelectedDate,
                  secondSelectedDate: secondSelectedDate,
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







// DateTime getLastDayOfMonth(DateTime date) {
//   DateTime firstDayNextMonth = (date.month < 12)
//       ? DateTime(date.year, date.month + 1, 1)
//       : DateTime(date.year + 1, 1, 1);
//   return firstDayNextMonth.subtract(const Duration(days: 1));
// }

// class CalendarPage extends StatefulWidget {
//   const CalendarPage({super.key});

//   @override
//   CalendarPageState createState() => CalendarPageState();
// }

// class CalendarPageState extends State<CalendarPage>   {
//   late DateTime _currentMonth;
//   late CleanCalendarController _calendarController;

//   DateTime? firstSelectedDate;
//   DateTime? secondSelectedDate;
//   TextEditingController reasonController = TextEditingController();

//   final List<int> _months = List.generate(12, (index) => index + 1);
//   late DateTime _initialMinDate;
//   late int _initialYear;
//   final List<int> _years = List.generate(20, (index) => DateTime.now().year - 10 + index);

//   @override
//   void initState() {
//     super.initState();
//     _initialMinDate = DateTime.now();
//     _initialYear = _initialMinDate.year;
//     _currentMonth = DateTime.now();
//     _calendarController = _createControllerForMonth(_currentMonth);
//   }

//   @override
//   void dispose() {
//     reasonController.dispose();
//     super.dispose();
//   }

//   DateTime getLastDayOfYear(DateTime date) {
//     return DateTime(date.year + 1, 1, 0);
//   }

//   CleanCalendarController _createControllerForMonth(DateTime month) {
//     DateTime effectiveMinDate;
//     if (month.year > _initialYear) {
//       effectiveMinDate = DateTime(month.year, 1, 1);
//     } else {
//       effectiveMinDate = _initialMinDate;
//     }

//     return CleanCalendarController(
//       minDate: effectiveMinDate,
//       maxDate: getLastDayOfYear(month),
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
//       onRangeSelected: (firstDate, secondDate) {},
//       weekdayStart: DateTime.monday,
//     );
//   }

//   void _updateCalendar(int year, int month) {
//     setState(() {
//       _currentMonth = DateTime(year, month, 1);
//       _calendarController.jumpToMonth(date: _currentMonth);
//       _calendarController = _createControllerForMonth(_currentMonth);
//     });
//   }

//   void _previousMonth() {
//     final now = DateTime.now();

//     if (_currentMonth.year == now.year && _currentMonth.month <= now.month) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("You can’t go to a past month!"),
//           duration: Duration(seconds: 2),
//         ),
//       );
//       return;
//     }

//     int newMonth = _currentMonth.month - 1;
//     int newYear = _currentMonth.year;

//     if (newMonth < 1) {
//       newMonth = 12;
//       newYear -= 1;
//     }

//     if (newYear < now.year) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("You can’t go to a previous year!"),
//           duration: Duration(seconds: 2),
//         ),
//       );
//       return;
//     }

//     _updateCalendar(newYear, newMonth);
//   }

//   void _nextMonth() {
//     int newMonth = _currentMonth.month + 1;
//     int newYear = _currentMonth.year;

//     if (newMonth > 12) {
//       newMonth = 1;
//       newYear += 1;
//     }

//     _updateCalendar(newYear, newMonth);
//   }

//   @override
//   Widget build(BuildContext context) {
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
//                 onPressed: () {
               
//                   context
                  
//                   .pushNamed(profileRouteName);
//                 },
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
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             const SizedBox(height: 16),

//             DropdownButtons(
//               currentMonth: _currentMonth,
//               years: _years,
//               months: _months,
//               onUpdateCalendar: _updateCalendar,
//             ),

//             const SizedBox(height: 16),

//             Calendar(calendarController: _calendarController),

//             const SizedBox(height: 16),

//             PrevAndNextButtons(
//               previousMonth: _previousMonth,
//               nextMonth: _nextMonth,
//             ),

//             const SizedBox(height: 16),

//             if (firstSelectedDate != null && secondSelectedDate != null) ...[
//               ReasonInput(controller: reasonController),
//               ConfirmButton(
//                 firstSelectedDate: firstSelectedDate,
//                 secondSelectedDate: secondSelectedDate,
//                 reasonController: reasonController,
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }