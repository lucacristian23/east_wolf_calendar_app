import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/bloc/theme_cubit/theme_cubit.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:scrollable_clean_calendar/controllers/clean_calendar_controller.dart';
import 'package:scrollable_clean_calendar/models/day_values_model.dart';
import 'package:scrollable_clean_calendar/scrollable_clean_calendar.dart';
import 'package:scrollable_clean_calendar/utils/enums.dart';

// ⚠️ Update imports as needed for your project structure
// import 'package:east_wolf_calendar_app/cubits/theme_cubit.dart'; 

// -----------------------------------------------------------------------------
// LOCAL MODEL
// -----------------------------------------------------------------------------
class AdminHolidayView {
  final String id;
  final String userId;
  final String userName; 
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final bool isReviewed;
  final bool isApproved;

  AdminHolidayView({
    required this.id,
    required this.userId,
    required this.userName,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.isReviewed,
    required this.isApproved,
  });
}

// -----------------------------------------------------------------------------
// MAIN PAGE: ADMIN CALENDAR
// -----------------------------------------------------------------------------
class AdminCalendarPage extends StatefulWidget {
  const AdminCalendarPage({super.key});

  @override
  State<AdminCalendarPage> createState() => _AdminCalendarPageState();
}

class _AdminCalendarPageState extends State<AdminCalendarPage> {
  late DateTime _currentMonth;
  late CleanCalendarController _calendarController;
  
  // 💾 DATA CACHE
  List<AdminHolidayView> _globalHolidays = [];
  List<Map<String, dynamic>> _allProjects = []; 
  
  // 🚀 OPTIMIZATION: Quick lookup map for the calendar cells
  Map<DateTime, int> _statusMap = {};

  bool _isLoading = true;

  late DateTime _initialMinDate;
  final List<int> _years = List.generate(
    20,
    (index) => DateTime.now().year - 2 + index, 
  );

  @override
  void initState() {
    super.initState();
    _initialMinDate = DateTime(DateTime.now().year - 2, 1, 1);
    _currentMonth = DateTime.now();
    _calendarController = _createControllerForMonth(_currentMonth);
    _fetchAllData();
  }

  // ⭐️ OPTIMIZED FETCH: Loads everything in 1 go
  Future<void> _fetchAllData() async {
    try {
      final results = await Future.wait([
        FirebaseFirestore.instance.collection('holidays').get(),
        FirebaseFirestore.instance.collection('projects').get(),
      ]);

      final holidayDocs = results[0].docs;
      final projectDocs = results[1].docs;

      // 1. Parse Holidays
      final holidays = holidayDocs.map((doc) {
        final data = doc.data();
        
        String name = "Unknown";
        if (data.containsKey('firstName') && data.containsKey('lastName')) {
          name = "${data['firstName']} ${data['lastName']}";
        } else if (data.containsKey('email')) {
          name = data['email'].toString().split('@')[0];
        }

        return AdminHolidayView(
          id: doc.id,
          userId: data['userId'] ?? '',
          userName: name,
          startDate: DateTime.parse(data['startDate']),
          endDate: DateTime.parse(data['endDate']),
          reason: data['reason'] ?? '',
          isReviewed: data['isReviewed'] ?? false,
          isApproved: data['isApproved'] ?? false,
        );
      }).toList();

      // 2. Parse Projects
      final projects = projectDocs.map((doc) {
        return {
          ...doc.data(),
          'id': doc.id,
        };
      }).toList();

      // 3. Generate Heat Map
      final Map<DateTime, int> newStatusMap = {};
      for (var h in holidays) {
        DateTime loopDay = h.startDate;
        while (!loopDay.isAfter(h.endDate)) {
          final normalizedDay = DateTime(loopDay.year, loopDay.month, loopDay.day);
          
          int priority = 1; 
          if (h.isApproved) priority = 3; 
          else if (!h.isReviewed) priority = 2; 

          if (newStatusMap.containsKey(normalizedDay)) {
            final existing = newStatusMap[normalizedDay]!;
            if (priority > existing) {
              newStatusMap[normalizedDay] = priority;
            }
          } else {
            newStatusMap[normalizedDay] = priority;
          }
          loopDay = loopDay.add(const Duration(days: 1));
        }
      }

      if (mounted) {
        setState(() {
          _globalHolidays = holidays;
          _allProjects = projects; 
          _statusMap = newStatusMap;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('❌ Error fetching global data: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  DateTime getLastDayOfYear(DateTime date) {
    return DateTime(date.year + 1, 1, 0);
  }

  CleanCalendarController _createControllerForMonth(DateTime month) {
    DateTime effectiveMinDate = (month.year > _initialMinDate.year)
        ? DateTime(month.year, 1, 1)
        : _initialMinDate;

    return CleanCalendarController(
      minDate: effectiveMinDate,
      maxDate: getLastDayOfYear(month),
      onDayTapped: (date) {
        _showWhoIsAway(date);
      },
      onRangeSelected: (firstDate, secondDate) {}, 
      weekdayStart: DateTime.monday,
    );
  }

  void _showWhoIsAway(DateTime date) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _WhoIsAwaySheet(
        date: date,
        allHolidays: _globalHolidays,
        allProjects: _allProjects, 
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
        centerTitle: false,
        automaticallyImplyLeading: false, 
        titleSpacing: 16,
        title: Row(
          children: [
            _YearSelector(
              currentYear: _currentMonth.year,
              years: _years,
              onYearChanged: _updateCalendar,
            ),
            const SizedBox(width: 8),
             const Text(
               "Overview",
               style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
             ),
          ],
        ),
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
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator())
              : Theme(
                  data: theme.copyWith(
                    textTheme: theme.textTheme.apply(
                      bodyColor: isDarkMode ? Colors.white : Colors.black,
                      displayColor: isDarkMode ? Colors.white : Colors.black,
                    ),
                  ),
                  child: _AdminCalendarWidget(
                    calendarController: _calendarController,
                    statusMap: _statusMap,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// INTERNAL CALENDAR WIDGET
// -----------------------------------------------------------------------------
class _AdminCalendarWidget extends StatelessWidget {
  final CleanCalendarController calendarController;
  final Map<DateTime, int> statusMap;

  const _AdminCalendarWidget({
    required this.calendarController,
    required this.statusMap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    Widget buildDayWidget(BuildContext context, DayValues dayValues) {
      final date = dayValues.day;
      final today = DateTime.now();
      final isToday = today.year == date.year && today.month == date.month && today.day == date.day;
      final isPast = date.isBefore(today);

      final normalize = (DateTime d) => DateTime(d.year, d.month, d.day);
      
      final currentKey = normalize(date);
      final prevKey = normalize(date.subtract(const Duration(days: 1)));
      final nextKey = normalize(date.add(const Duration(days: 1)));

      final status = statusMap[currentKey] ?? 0;
      final prevStatus = statusMap[prevKey] ?? 0;
      final nextStatus = statusMap[nextKey] ?? 0;

      Color backgroundColor = Colors.transparent;
      Color textColor = isDarkMode ? Colors.white : Colors.black87;
      BorderRadius borderRadius = BorderRadius.circular(6);

      if (status > 0) {
        textColor = Colors.white;

        Color baseColor;
        if (status == 3) baseColor = Colors.green.shade600; 
        else if (status == 2) baseColor = const Color(0xFF6C25FF); 
        else baseColor = Colors.red.shade400; 

        final isStart = status != prevStatus;
        final isEnd = status != nextStatus;

        if (isStart && isEnd) {
          backgroundColor = baseColor;
          borderRadius = BorderRadius.circular(12);
        } else if (isStart) {
          backgroundColor = baseColor;
          borderRadius = const BorderRadius.horizontal(left: Radius.circular(12));
        } else if (isEnd) {
          backgroundColor = baseColor;
          borderRadius = const BorderRadius.horizontal(right: Radius.circular(12));
        } else {
          backgroundColor = baseColor.withOpacity(0.6); 
          borderRadius = BorderRadius.zero;
        }
      }

      final todayDotColor = isDarkMode 
          ? const Color(0xFF7C4DFF) 
          : const Color(0xFF6200EA);

      return Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: borderRadius,
          border: Border(
            top: BorderSide(
              color: isDarkMode ? Colors.white10 : Colors.grey.shade200,
              width: 1,
            ),
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (isToday)
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: todayDotColor,
                  shape: BoxShape.circle,
                ),
              ),

            Text(
              '${date.day}',
              style: TextStyle(
                color: isToday 
                    ? Colors.white
                    : (status > 0 ? Colors.white : (isPast ? textColor.withOpacity(0.5) : textColor)),
                fontWeight: isToday ? FontWeight.w900 : FontWeight.w400,
                fontSize: 18,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: ScrollableCleanCalendar(
        calendarController: calendarController,
        layout: Layout.DEFAULT,
        calendarCrossAxisSpacing: 0,
        calendarMainAxisSpacing: 0,
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 120),
        showWeekdays: false,
        dayBuilder: buildDayWidget,
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// SHEET: "WHO IS AWAY?" (With Pixel-Perfect Consistency)
// -----------------------------------------------------------------------------
class _WhoIsAwaySheet extends StatelessWidget {
  final DateTime date;
  final List<AdminHolidayView> allHolidays;
  final List<Map<String, dynamic>> allProjects;

  const _WhoIsAwaySheet({
    required this.date,
    required this.allHolidays,
    required this.allProjects,
  });

  List<String> _getProjectConflicts(List<AdminHolidayView> activeHolidays) {
    if (activeHolidays.isEmpty) return [];

    final awayUserIds = activeHolidays.map((h) => h.userId).toSet();
    final List<String> warnings = [];

    for (var project in allProjects) {
      final members = project['memberUids'] as List?;
      if (members == null) continue;

      int count = 0;
      for (var uid in members) {
        if (awayUserIds.contains(uid)) {
          count++;
        }
      }

      if (count >= 2) {
        final projectName = project['name'] ?? 'Unknown Project';
        warnings.add("$count members of '$projectName'");
      }
    }
    return warnings;
  }

  void _showAllUserProjects(BuildContext context, String userName, List<Map<String, dynamic>> projects) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF1C1C1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[400], borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 20),
            Text("Projects for $userName", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),
            
            // ⭐️ FULL GRID (3 ITEMS PER ROW - FIXED WIDTH & HEIGHT)
            LayoutBuilder(
              builder: (context, constraints) {
                final double spacing = 8.0;
                final double itemWidth = (constraints.maxWidth - (spacing * 2)) / 3;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: projects.map((p) => Container(
                    width: itemWidth,
                    height: 32, // ⭐️ FIXED HEIGHT for all chips
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: isDarkMode ? Colors.white10 : Colors.grey[200],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      p['name'] ?? 'Project',
                      style: TextStyle(fontSize: 12, color: isDarkMode ? Colors.white70 : Colors.black87),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  )).toList(),
                );
              }
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final DateFormat rangeFormat = DateFormat('MMM d'); 

    final check = DateTime(date.year, date.month, date.day);
    
    final activeHolidays = allHolidays.where((h) {
      final start = DateTime(h.startDate.year, h.startDate.month, h.startDate.day);
      final end = DateTime(h.endDate.year, h.endDate.month, h.endDate.day);
      return !check.isBefore(start) && !check.isAfter(end);
    }).toList();

    final conflictWarnings = _getProjectConflicts(activeHolidays);
    
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1C1C1E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      constraints: BoxConstraints(
        minHeight: 200, 
        maxHeight: MediaQuery.of(context).size.height * 0.75,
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
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          Text(
            DateFormat('EEEE, MMMM d').format(date),
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          
          if (conflictWarnings.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.withOpacity(0.5)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: conflictWarnings.map((w) => Padding(
                        padding: const EdgeInsets.only(bottom: 2.0),
                        child: Text(
                          "$w are away.", 
                          style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                      )).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          if (activeHolidays.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_outline, size: 48, color: Colors.grey[400]),
                    const SizedBox(height: 12),
                    Text(
                      "No one is away today.",
                      style: TextStyle(color: Colors.grey[600], fontSize: 16),
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${activeHolidays.length} people away",
                    style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        children: activeHolidays.map((h) {
                          Color statusColor;
                          String statusText;
                          
                          if (h.isApproved) {
                            statusColor = Colors.green;
                            statusText = "Approved";
                          } else if (!h.isReviewed) {
                            statusColor = const Color(0xFF6C25FF); 
                            statusText = "Pending";
                          } else {
                            statusColor = Colors.red;
                            statusText = "Rejected";
                          }

                          final String rangeText = "${rangeFormat.format(h.startDate)} - ${rangeFormat.format(h.endDate)}";

                          final userProjects = allProjects.where((project) {
                            final List uids = project['memberUids'] ?? [];
                            return uids.contains(h.userId);
                          }).toList();

                          const int maxVisible = 3; 
                          final int remainingCount = userProjects.length - maxVisible;
                          final visibleProjects = userProjects.take(maxVisible).toList();

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDarkMode ? Colors.white10 : Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            // ⭐️ 1. ENFORCE MIN HEIGHT
                            constraints: const BoxConstraints(minHeight: 90),
                            child: Row( 
                              crossAxisAlignment: CrossAxisAlignment.center, 
                              children: [
                                CircleAvatar(
                                  backgroundColor: theme.colorScheme.primary.withOpacity(0.2),
                                  child: Text(
                                    h.userName.isNotEmpty ? h.userName[0].toUpperCase() : '?', 
                                    style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)
                                  ),
                                ),
                                const SizedBox(width: 12),
                                
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              h.userName, 
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: statusColor.withOpacity(0.15),
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(color: statusColor.withOpacity(0.5))
                                            ),
                                            child: Text(
                                              statusText, 
                                              style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11)
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      
                                      Row(
                                        children: [
                                          Icon(Icons.calendar_today, size: 12, color: isDarkMode ? Colors.white54 : Colors.grey[600]),
                                          const SizedBox(width: 4),
                                          Text(
                                            rangeText,
                                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isDarkMode ? Colors.white70 : Colors.grey[800]),
                                          ),
                                        ],
                                      ),
                                      
                                      // ⭐️ 2. CONSISTENT SPACE RESERVATION (Always renders space)
                                      const SizedBox(height: 8),
                                      if (userProjects.isNotEmpty)
                                        Row(
                                          children: [
                                            ...visibleProjects.map((p) {
                                              return Padding(
                                                padding: const EdgeInsets.only(right: 6.0),
                                                child: Container(
                                                  constraints: const BoxConstraints(maxWidth: 80),
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: isDarkMode ? Colors.white10 : Colors.grey[200],
                                                    borderRadius: BorderRadius.circular(6),
                                                    border: Border.all(color: isDarkMode ? Colors.white12 : Colors.grey[300]!)
                                                  ),
                                                  child: Text(
                                                    p['name'] ?? 'Project',
                                                    style: TextStyle(fontSize: 10, color: isDarkMode ? Colors.white70 : Colors.black87),
                                                    overflow: TextOverflow.ellipsis,
                                                    maxLines: 1,
                                                  ),
                                                ),
                                              );
                                            }),

                                            if (remainingCount > 0)
                                              InkWell(
                                                onTap: () => _showAllUserProjects(context, h.userName, userProjects),
                                                child: Padding(
                                                  padding: const EdgeInsets.only(left: 2.0),
                                                  child: Text(
                                                    "+ $remainingCount more...",
                                                    style: TextStyle(
                                                      fontSize: 10, 
                                                      fontWeight: FontWeight.bold,
                                                      color: theme.colorScheme.primary
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        )
                                      else 
                                        // ⭐️ 3. DUMMY PLACEHOLDER FOR EMPTY STATE
                                        // This SizedBox height must match the chip height (~24px) to ensure Nigel Smith's card is same size
                                        const SizedBox(height: 24),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// HELPER: YEAR SELECTOR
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

    return Center(
      child: SizedBox(
        width: 150,
        child: GestureDetector(
          onTap: () => _showYearPicker(context, isDarkMode),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: isDarkMode ? const Color(0xFF2C2C2E) : Colors.white,
              border: Border.all(
                color: isDarkMode ? Colors.white10 : Colors.grey.shade300,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  currentYear.toString(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 24,
                  color: theme.colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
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
        children: weekdays.map((day) {
          return Expanded(
            child: Center(
              child: Text(
                day,
                style: TextStyle(
                  color: (day == 'S') 
                      ? (isDarkMode ? Colors.grey[400] : Colors.grey[600]) 
                      : (isDarkMode ? Colors.white : Colors.black87),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}