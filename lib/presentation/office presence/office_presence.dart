import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/components.dart/day_card.dart';
import 'package:east_wolf_calendar_app/components.dart/employee_card.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:east_wolf_calendar_app/utils/info%20action%20tile/info_action_tile.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';


class OfficePresencePage extends StatefulWidget {
  const OfficePresencePage({super.key});

  @override
  State<OfficePresencePage> createState() => _OfficePresencePageState();
}

class _OfficePresencePageState extends State<OfficePresencePage> {
  late DateTime _startOfCurrentWeek;
  late List<DateTime> _currentWeekDays;
  late List<DateTime> _nextWeekDays;

  @override
  void initState() {
    super.initState();
    _calculateWeeks();
  }

  void _calculateWeeks() {
    final now = DateTime.now();
    _startOfCurrentWeek = now.subtract(Duration(days: now.weekday - 1));
    _startOfCurrentWeek = DateTime(
      _startOfCurrentWeek.year,
      _startOfCurrentWeek.month,
      _startOfCurrentWeek.day,
    );

    _currentWeekDays = List.generate(
      7,
      (index) => _startOfCurrentWeek.add(Duration(days: index)),
    );

    _nextWeekDays = List.generate(
      7,
      (index) => _startOfCurrentWeek.add(Duration(days: index + 7)),
    );
  }

  Color _getCardColor(bool isDarkMode) {
    return isDarkMode ? const Color(0xFF2C2C2E) : Colors.white;
  }

  Color _getTextColor(bool isDarkMode) {
    return isDarkMode ? Colors.white : Colors.black87;
  }

  // ⭐️ Pure iOS Wheel Picker (No Buttons, Save on Dismiss)
  Future<TimeOfDay?> _showCleanCupertinoTimePicker(
      BuildContext context, TimeOfDay initial) async {
    TimeOfDay tempTime = initial;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDarkMode ? const Color(0xFF2C2C2E) : Colors.white;

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useRootNavigator: true, // Covers Bottom Nav Bar
      builder: (BuildContext builderContext) {
        return Container(
          height: 250, 
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Drag Handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 10),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Wheel
              Expanded(
                child: CupertinoTheme(
                  data: CupertinoThemeData(
                    brightness: isDarkMode ? Brightness.dark : Brightness.light,
                    textTheme: CupertinoTextThemeData(
                      dateTimePickerTextStyle: TextStyle(
                        color: isDarkMode ? Colors.white : Colors.black87,
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.time,
                    initialDateTime:
                        DateTime(2024, 1, 1, initial.hour, initial.minute),
                    onDateTimeChanged: (DateTime newDateTime) {
                      tempTime = TimeOfDay.fromDateTime(newDateTime);
                    },
                    use24hFormat: MediaQuery.of(context).alwaysUse24HourFormat,
                  ),
                ),
              ),
              // Safe area padding
              SizedBox(height: MediaQuery.of(context).padding.bottom + 10),
            ],
          ),
        );
      },
    );

    return tempTime;
  }

  // Helper to parse time string "9:30 AM" back to TimeOfDay
  TimeOfDay _parseTime(String? timeString) {
    if (timeString == null || timeString.isEmpty) return TimeOfDay.now();
    try {
      final format = DateFormat.jm(); // "9:30 AM"
      final dt = format.parse(timeString);
      return TimeOfDay.fromDateTime(dt);
    } catch (e) {
      return TimeOfDay.now();
    }
  }

  Future<void> _submitPresence({
    required BuildContext context,
    required DateTime date,
    required TimeOfDay time,
    required String note,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("You're on the list! 🏢"), backgroundColor: Colors.purple),
    );

    final error = await context.read<DataCubit>().submitOfficePresence(
          date: date,
          time: time,
          note: note,
          context: context,
        );

    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _updatePresenceTime({
    required BuildContext context,
    required String dateString,
    required TimeOfDay newTime,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Time updated!"), backgroundColor: Colors.purple),
    );

    try {
      final docId = '${user.uid}_$dateString';
      await FirebaseFirestore.instance
          .collection('office_presence')
          .doc(docId)
          .update({
        'arrivalTime': newTime.format(context),
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to update time: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _updatePresenceNote({
    required BuildContext context,
    required String dateString,
    required String newNote,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Note updated!"), backgroundColor: Colors.purple),
    );

    try {
      final docId = '${user.uid}_$dateString';
      await FirebaseFirestore.instance
          .collection('office_presence')
          .doc(docId)
          .update({
        'note': newNote.trim(),
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to update note: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _cancelPresence({
    required BuildContext context,
    required String dateString,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final docId = '${user.uid}_$dateString';
      await FirebaseFirestore.instance
          .collection('office_presence')
          .doc(docId)
          .delete();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Attendance cancelled."), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to cancel: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _confirmCancelPresence(
    BuildContext context,
    String dateString,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Attendance'),
        content: const Text(
          'Are you sure you want to cancel your attendance for this day?',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Go Back'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (context.mounted) {
        await _cancelPresence(context: context, dateString: dateString);
      }
    }
  }

  // ⭐️ NOTE EDITOR BOTTOM SHEET
  Future<void> _showNoteEditor(
      BuildContext context, String currentNote, String dateString) async {
    final controller = TextEditingController(text: currentNote);
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    // Style variables
    final backgroundColor = isDarkMode ? const Color(0xFF2C2C2E) : Colors.white;
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final inputFill = isDarkMode ? Colors.black12 : Colors.grey[100];

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: true, // Ensures it's above everything
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom, // Keyboard handling
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                Text(
                  "Update Note",
                  style: TextStyle(
                    fontSize: 20, 
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 16),

                // Note Input
                TextField(
                  controller: controller,
                  autofocus: true, // Focus automatically
                  maxLines: 3,
                  style: TextStyle(color: textColor),
                  decoration: InputDecoration(
                    hintText: "e.g., bringing donuts 🍩",
                    hintStyle: TextStyle(
                      color: isDarkMode ? Colors.white38 : Colors.grey,
                    ),
                    filled: true,
                    fillColor: inputFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
                const SizedBox(height: 24),

                // Save Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      _updatePresenceNote(
                        context: context,
                        dateString: dateString,
                        newNote: controller.text,
                      );
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      "Save Note",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                
                // Cancel Button
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      "Cancel",
                      style: TextStyle(color: textColor.withOpacity(0.6)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDayDetails(BuildContext context, DateTime date) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final backgroundColor = isDarkMode ? const Color(0xFF1C1C1E) : Colors.white;
    final textColor = _getTextColor(isDarkMode);

    final dateString = DateFormat('yyyy-MM-dd').format(date);
    final currentUser = FirebaseAuth.instance.currentUser;

    TimeOfDay selectedTime = const TimeOfDay(hour: 9, minute: 0);
    final noteController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Stack(
                children: [
                  Column(
                    children: [
                      // Header
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          children: [
                            Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.grey[400],
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              DateFormat('EEEE, MMMM d').format(date),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Employee List
                      Expanded(
                        child: StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('office_presence')
                              .where('dateString', isEqualTo: dateString)
                              .snapshots(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            if (!snapshot.hasData ||
                                snapshot.data!.docs.isEmpty) {
                              return Align(
                                alignment: const Alignment(0, -0.6),
                                child: Text(
                                  "No one has announced yet.\nBe the first!",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: textColor.withOpacity(0.6),
                                    fontSize: 16,
                                  ),
                                ),
                              );
                            }

                            final docs = snapshot.data!.docs;

                            return ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 250),
                              itemCount: docs.length,
                              itemBuilder: (context, index) {
                                final data =
                                    docs[index].data() as Map<String, dynamic>;
                                final firstName = data['userFirstName'] ?? '';
                                final lastName = data['userLastName'] ?? '';
                                final fullName = '$firstName $lastName'.trim();
                                final time = data['arrivalTime'] ?? '--:--';
                                final note = data['note'] ?? '';
                                final avatarUrl = data['userAvatarUrl'];

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: EmployeeCard(
                                    name: fullName.isEmpty
                                        ? 'Unknown'
                                        : fullName,
                                    time: time,
                                    note: note,
                                    avatarUrl: avatarUrl,
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  // User Announce HUD
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: StreamBuilder<DocumentSnapshot>(
                      stream: currentUser != null
                          ? FirebaseFirestore.instance
                              .collection('office_presence')
                              .doc('${currentUser.uid}_$dateString')
                              .snapshots()
                          : null,
                      builder: (context, userSnapshot) {
                        final isGoing =
                            userSnapshot.hasData && userSnapshot.data!.exists;

                        const hudPadding = EdgeInsets.fromLTRB(20, 20, 20, 120);

                        // Case A: Already Going (Edit Mode)
                        if (isGoing) {
                          final data =
                              userSnapshot.data!.data() as Map<String, dynamic>;
                          final myTimeStr = data['arrivalTime'];
                          final myNote = data['note'] ?? '';

                          return Container(
                            padding: hudPadding,
                            decoration: BoxDecoration(
                              color: isDarkMode
                                  ? const Color(0xFF2C2C2E)
                                  : Colors.grey[100],
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(24),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, -4),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        "You are going!",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.check_circle_rounded,
                                      size: 18,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),

                                // TIME EDIT ROW
                                InfoActionTile(
                                  leadingIcon: Icons.access_time_rounded,
                                  leadingIconColor: textColor,
                                  text: "Arriving at $myTimeStr",
                                  textStyle: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: textColor,
                                  ),
                                  backgroundColor: isDarkMode
                                      ? Colors.black26
                                      : Colors.white,
                                  actionIconColor: theme.colorScheme.primary,
                                  onActionTap: () async {
                                    // Clean iOS Picker
                                    final picked = await _showCleanCupertinoTimePicker(
                                      context,
                                      _parseTime(myTimeStr),
                                    );
                                    
                                    if (picked != null) {
                                      final newTimeStr = picked.format(context);
                                      if (newTimeStr != myTimeStr) {
                                        _updatePresenceTime(
                                          context: context,
                                          dateString: dateString,
                                          newTime: picked,
                                        );
                                      }
                                    }
                                  },
                                ),

                                const SizedBox(height: 8),

                                // NOTE EDIT ROW
                                InfoActionTile(
                                  leadingIcon: Icons.notes_rounded,
                                  leadingIconColor: textColor,
                                  text: myNote.isEmpty
                                      ? "Add a note..."
                                      : myNote,
                                  textStyle: TextStyle(
                                    fontSize: 14,
                                    color: myNote.isEmpty
                                        ? textColor.withOpacity(0.5)
                                        : textColor,
                                    fontStyle: myNote.isEmpty
                                        ? FontStyle.italic
                                        : FontStyle.normal,
                                  ),
                                  backgroundColor: isDarkMode
                                      ? Colors.black26
                                      : Colors.white,
                                  actionIconColor: theme.colorScheme.primary,
                                  onActionTap: () {
                                    _showNoteEditor(
                                        context, myNote, dateString);
                                  },
                                ),

                                const SizedBox(height: 9),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      _confirmCancelPresence(
                                          context, dateString);
                                    },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.red,
                                      side: const BorderSide(color: Colors.red),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 2,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    icon: const Icon(Icons.cancel_outlined),
                                    label: const Text("Cancel Attendance"),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        // Case B: Not Going -> Show Join UI
                        return Container(
                          padding: hudPadding,
                          decoration: BoxDecoration(
                            color: isDarkMode
                                ? const Color(0xFF2C2C2E)
                                : Colors.grey[100],
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, -4),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Going to the office?",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  // Time Picker
                                  Expanded(
                                    flex: 2,
                                    child: InkWell(
                                      onTap: () async {
                                        // Clean iOS Picker
                                        final picked = await _showCleanCupertinoTimePicker(
                                          context,
                                          selectedTime,
                                        );
                                        if (picked != null) {
                                          setModalState(() {
                                            selectedTime = picked;
                                          });
                                        }
                                      },
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isDarkMode
                                              ? Colors.black26
                                              : Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: isDarkMode
                                                ? Colors.white24
                                                : Colors.grey[300]!,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.access_time_rounded,
                                              size: 20,
                                              color: textColor,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              selectedTime.format(context),
                                              style: TextStyle(
                                                color: textColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // Join Button
                                  Expanded(
                                    flex: 3,
                                    child: ElevatedButton(
                                      onPressed: () {
                                        _submitPresence(
                                          context: context,
                                          date: date,
                                          time: selectedTime,
                                          note: noteController.text,
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: theme.primaryColor,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        elevation: 0,
                                      ),
                                      child: const Text(
                                        "I'm Going!",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: noteController,
                                decoration: InputDecoration(
                                  hintText:
                                      "Add a note (e.g., bringing donuts 🍩)",
                                  hintStyle: TextStyle(
                                    color: isDarkMode
                                        ? Colors.white38
                                        : Colors.grey,
                                  ),
                                  filled: true,
                                  fillColor: isDarkMode
                                      ? Colors.black26
                                      : Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                ),
                                style: TextStyle(color: textColor),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final textColor = _getTextColor(isDarkMode);
    final cardColor = _getCardColor(isDarkMode);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Who’s In?",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          children: [
            _buildSectionHeader("Current Week", textColor),
            const SizedBox(height: 12),
            ..._currentWeekDays.map(
              (date) => DayCard(
                date: date,
                theme: theme,
                isDarkMode: isDarkMode,
                cardColor: cardColor,
                textColor: textColor,
                onTap: () => _showDayDetails(context, date),
              ),
            ),
            const SizedBox(height: 32),
            _buildSectionHeader("Next Week", textColor),
            const SizedBox(height: 12),
            ..._nextWeekDays.map(
              (date) => DayCard(
                date: date,
                theme: theme,
                isDarkMode: isDarkMode,
                cardColor: cardColor,
                textColor: textColor,
                onTap: () => _showDayDetails(context, date),
              ),
            ),
            const SizedBox(height: 250),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
      ),
    );
  }
}