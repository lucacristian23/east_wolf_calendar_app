import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/components.dart/day_card.dart';
import 'package:east_wolf_calendar_app/components.dart/employee_card.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../components.dart/presence.hud.dart';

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

  Future<void> _submitPresence({
    required BuildContext context,
    required DateTime date,
    required TimeOfDay time,
    required String note,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // 1. Optimistic UI: Show success immediately
    showInstantSnackBar(context, "You're on the list! 🏢");

    // 2. Call Cubit to handle the logic (DB Write)
    final error = await context.read<DataCubit>().submitOfficePresence(
          date: date,
          time: time,
          note: note,
          context: context,
        );

    // 3. Handle Error
    if (error != null && mounted) {
      showInstantSnackBar(
        context,
        error,
        backgroundColor: Colors.red,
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

    showInstantSnackBar(context, "Time updated!");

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
        showInstantSnackBar(
          context,
          "Failed to update time: $e",
          backgroundColor: Colors.red,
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

    showInstantSnackBar(context, "Note updated!");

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
        showInstantSnackBar(
          context,
          "Failed to update note: $e",
          backgroundColor: Colors.red,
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
        showInstantSnackBar(context, "Attendance cancelled.");
      }
    } catch (e) {
      if (mounted) {
        showInstantSnackBar(
          context,
          "Failed to cancel: $e",
          backgroundColor: Colors.red,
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

  void _showDayDetails(BuildContext context, DateTime date) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final backgroundColor = isDarkMode ? const Color(0xFF1C1C1E) : Colors.white;
    final textColor = _getTextColor(isDarkMode);

    final dateString = DateFormat('yyyy-MM-dd').format(date);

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
              child: Column(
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

                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return Center(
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
                          padding: const EdgeInsets.symmetric(horizontal: 16),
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
                                name: fullName.isEmpty ? 'Unknown' : fullName,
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

                
                  PresenceHud(
                    date: date,
                    dateString: dateString,
                    isDarkMode: isDarkMode,
                    theme: theme,
                    textColor: textColor,
                    onSubmit: (time, note) {
                      _submitPresence(
                        context: context,
                        date: date,
                        time: time,
                        note: note,
                      );
                    },
                    onUpdateTime: (time) {
                      _updatePresenceTime(
                        context: context,
                        dateString: dateString,
                        newTime: time,
                      );
                    },
                    onUpdateNote: (note) {
                      _updatePresenceNote(
                        context: context,
                        dateString: dateString,
                        newNote: note,
                      );
                    },
                    onCancel: () {
                      _confirmCancelPresence(context, dateString);
                    },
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.of(context).pop(),
          iconSize: 25,
        ),
        title: const Text(
          "Office Schedule",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: isDarkMode
                  ? const Icon(
                      Icons.light_mode_outlined,
                      key: ValueKey('moon'),
                      size: 25,
                    )
                  : const Icon(
                      Icons.dark_mode_outlined,
                      key: ValueKey('sun'),
                      size: 25,
                    ),
            ),
            onPressed: () {
              context.read<ThemeCubit>().toggleTheme();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16.0),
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
            const SizedBox(height: 40),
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