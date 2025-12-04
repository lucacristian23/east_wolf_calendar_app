import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/components.dart/employee_card.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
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

  Future<void> _submitPresence({
    required BuildContext context,
    required DateTime date,
    required TimeOfDay time,
    required String note,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // 1. OPTIMISTIC UPDATE: Show Success immediately
    // Removed Navigator.pop(context) so the modal stays open
    showInstantSnackBar(context, "You're on the list! 🏢");
                                                                               //De unde stie in punctul asta sa arate presence ul in interfata??
                                                                               //Nu ar trebui sa citesc userul din login cubit???
    // 2. Background Operation
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final userData = userDoc.data();
      final firstName = userData?['firstName'] ?? '';
      final lastName = userData?['lastName'] ?? '';
      final avatarUrl = userData?['avatarUrl'];

      final dateString = DateFormat('yyyy-MM-dd').format(date);
      final docId = '${user.uid}_$dateString';

      await FirebaseFirestore.instance
          .collection('office_presence')
          .doc(docId)
          .set({
            'userId': user.uid,
            'date': Timestamp.fromDate(date),
            'dateString': dateString,
            'arrivalTime': time.format(context),
            'note': note.trim(),
            'createdAt': FieldValue.serverTimestamp(),
            'userFirstName': firstName,
            'userLastName': lastName,
            'userAvatarUrl': avatarUrl,
          });
    } catch (e) {
      if (mounted) {
        showInstantSnackBar(
          context,
          "Failed to sync presence: $e",
          backgroundColor: Colors.red,
        );
      }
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
          .update({'arrivalTime': newTime.format(context)});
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

  // ⭐️ NEW: Confirmation Dialog Logic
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
    final cardColor = _getCardColor(isDarkMode);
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
              child: Column(
                children: [
                  // 1. Header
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

                  // 2. Employee List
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

                  // 3. User Announce HUD
                  StreamBuilder<DocumentSnapshot>(
                    stream: currentUser != null
                        ? FirebaseFirestore.instance
                              .collection('office_presence')
                              .doc('${currentUser.uid}_$dateString')
                              .snapshots()
                        : null,
                    builder: (context, userSnapshot) {
                      final isGoing =
                          userSnapshot.hasData && userSnapshot.data!.exists;

                      // Case A: Already Going
                      if (isGoing) {
                        final data =
                            userSnapshot.data!.data() as Map<String, dynamic>;
                        final myTime = data['arrivalTime'];
                        final myNote = data['note'];

                        return Container(
                          padding: EdgeInsets.only(
                            left: 20,
                            right: 20,
                            top: 20,
                            bottom:
                                MediaQuery.of(context).viewInsets.bottom + 20,
                          ),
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "You are going!",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: theme.colorScheme.primary,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isDarkMode
                                      ? Colors.black26
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.access_time_rounded,
                                          size: 20,
                                          color: textColor,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          "Arriving at $myTime",
                                          style: TextStyle(
                                            color: textColor,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit_rounded,
                                        size: 20,
                                      ),
                                      color: theme.colorScheme.primary,
                                      tooltip: "Edit Arrival Time",
                                      onPressed: () async {
                                        final TimeOfDay? picked =
                                            await showTimePicker(
                                              context: context,
                                              initialTime: TimeOfDay.now(),
                                            );
                                        if (picked != null) {
                                          _updatePresenceTime(
                                            context: context,
                                            dateString: dateString,
                                            newTime: picked,
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),

                              if (myNote != null && myNote.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: Text(
                                    "Note: $myNote",
                                    style: TextStyle(
                                      color: textColor.withOpacity(0.7),
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ),
                              ],

                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    // ⭐️ Call Confirmation Dialog
                                    _confirmCancelPresence(context, dateString);
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.red,
                                    side: const BorderSide(color: Colors.red),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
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
                        padding: EdgeInsets.only(
                          left: 20,
                          right: 20,
                          top: 20,
                          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                        ),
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
                                      final TimeOfDay? picked =
                                          await showTimePicker(
                                            context: context,
                                            initialTime: selectedTime,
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
                                        borderRadius: BorderRadius.circular(12),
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
                                        borderRadius: BorderRadius.circular(12),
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
                            // Note Field
                            TextField(
                              controller: noteController,
                              decoration: InputDecoration(
                                hintText:
                                    "Add a note...",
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
              (date) =>
                  _buildDayCard(date, theme, isDarkMode, cardColor, textColor),
            ),
            const SizedBox(height: 32),
            _buildSectionHeader("Next Week", textColor),
            const SizedBox(height: 12),
            ..._nextWeekDays.map(
              (date) =>
                  _buildDayCard(date, theme, isDarkMode, cardColor, textColor),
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

  Widget _buildDayCard(
    DateTime date,
    ThemeData theme,
    bool isDarkMode,
    Color cardColor,
    Color textColor,
  ) {
    final dayName = DateFormat('EEEE').format(date);
    final dayNumber = DateFormat('d').format(date);
    final monthName = DateFormat('MMM').format(date);

    final isToday =
        DateTime.now().day == date.day &&
        DateTime.now().month == date.month &&
        DateTime.now().year == date.year;

    final highlightColor = theme.colorScheme.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: isToday ? Border.all(color: highlightColor, width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _showDayDetails(context, date),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                // Date Column
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isToday
                        ? highlightColor.withOpacity(0.1)
                        : (isDarkMode ? Colors.black12 : Colors.grey[100]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        monthName.toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isToday
                              ? highlightColor
                              : (isDarkMode
                                    ? Colors.white70
                                    : Colors.grey[600]),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        dayNumber,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: isToday ? highlightColor : textColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),

                // Info / Facepile Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dayName,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // ⭐️ LIVE PREVIEW STREAM
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('office_presence')
                            .where(
                              'dateString',
                              isEqualTo: DateFormat('yyyy-MM-dd').format(date),
                            )
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData ||
                              snapshot.data!.docs.isEmpty) {
                            return Row(
                              children: [
                                Icon(
                                  Icons.people_outline_rounded,
                                  size: 16,
                                  color: isDarkMode
                                      ? Colors.white54
                                      : Colors.grey,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "No one yet",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDarkMode
                                        ? Colors.white54
                                        : Colors.grey,
                                  ),
                                ),
                              ],
                            );
                          }

                          final docs = snapshot.data!.docs;
                          final count = docs.length;

                          return Row(
                            children: [
                              _AvatarPreviewStack(
                                docs: docs,
                                maxAvatars: 3,
                                totalCount: count,
                                isDarkMode: isDarkMode,
                                theme: theme,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "$count going",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: isDarkMode
                                      ? Colors.white70
                                      : Colors.grey[800],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: isDarkMode ? Colors.white24 : Colors.black12,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ⭐️ Facepile Stack
class _AvatarPreviewStack extends StatelessWidget {
  final List<QueryDocumentSnapshot> docs;
  final int maxAvatars;
  final int totalCount;
  final bool isDarkMode;
  final ThemeData theme;

  const _AvatarPreviewStack({
    required this.docs,
    required this.maxAvatars,
    required this.totalCount,
    required this.isDarkMode,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    // Take up to max avatars
    final displayDocs = docs.take(maxAvatars).toList();
    // Do we need a +N indicator?
    final showIndicator = totalCount > maxAvatars;

    double width = 0;
    if (displayDocs.isNotEmpty) {
      width = 26.0 + (displayDocs.length - 1) * 18.0;
      if (showIndicator) width += 18.0;
    }

    return SizedBox(
      height: 26,
      width: width + 10, // slight buffer
      child: Stack(
        children: [
          for (int i = 0; i < displayDocs.length; i++) ...[
            Positioned(
              left: i * 18.0,
              child: _buildAvatarCircle(displayDocs[i]),
            ),
          ],
          if (showIndicator)
            Positioned(
              left: displayDocs.length * 18.0,
              child: _buildIndicatorCircle(totalCount - maxAvatars),
            ),
        ],
      ),
    );
  }

  Widget _buildAvatarCircle(QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final url = data['userAvatarUrl'] as String?;
    final name = (data['userFirstName'] as String?) ?? '?';

    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isDarkMode
              ? const Color(0xFF2C2C2E)
              : Colors.white, // Match card color for cutout effect
          width: 2,
        ),
        image: url != null
            ? DecorationImage(
                image: NetworkImage(url),
                fit: BoxFit.cover,
                // Add error builder to prevent 403 crashes on avatars
                onError: (exception, stackTrace) => {},
              )
            : null,
        color: theme.colorScheme.primary.withOpacity(0.2),
      ),
      alignment: Alignment.center,
      child: url == null
          ? Text(
              name.isNotEmpty ? name[0] : '?',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            )
          : null,
    );
  }

  Widget _buildIndicatorCircle(int remaining) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDarkMode ? Colors.grey[700] : Colors.grey[200],
        border: Border.all(
          color: isDarkMode ? const Color(0xFF2C2C2E) : Colors.white,
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        '+$remaining',
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: isDarkMode ? Colors.white : Colors.black87,
        ),
      ),
    );
  }
}

// class _EmployeeCard extends StatelessWidget {
//   final String name;
//   final String time;
//   final String note;
//   final String? avatarUrl;
//   final bool isDarkMode;
//   final Color cardColor;
//   final Color textColor;

//   const _EmployeeCard({
//     required this.name,
//     required this.time,
//     required this.note,
//     this.avatarUrl,
//     required this.isDarkMode,
//     required this.cardColor,
//     required this.textColor,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: cardColor,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.05),
//             blurRadius: 6,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           // ⭐️ Avatar
//           CircleAvatar(
//             radius: 24,
//             backgroundColor: Theme.of(
//               context,
//             ).colorScheme.primary.withOpacity(0.1),
//             backgroundImage: avatarUrl != null
//                 ? NetworkImage(avatarUrl!)
//                 : null,
//             onBackgroundImageError: (_, __) {}, // Prevent crash on 403
//             child: avatarUrl == null
//                 ? Text(
//                     name.isNotEmpty ? name[0].toUpperCase() : '?',
//                     style: TextStyle(
//                       fontWeight: FontWeight.bold,
//                       color: Theme.of(context).colorScheme.primary,
//                     ),
//                   )
//                 : null,
//           ),
//           const SizedBox(width: 16),
//           // ⭐️ Info
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   name,
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: textColor,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Row(
//                   children: [
//                     Icon(
//                       Icons.access_time_rounded,
//                       size: 14,
//                       color: isDarkMode ? Colors.white54 : Colors.grey[600],
//                     ),
//                     const SizedBox(width: 4),
//                     Text(
//                       "Arriving at $time",
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: isDarkMode ? Colors.white54 : Colors.grey[600],
//                       ),
//                     ),
//                   ],
//                 ),
//                 if (note.isNotEmpty) ...[
//                   const SizedBox(height: 6),
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 8,
//                       vertical: 4,
//                     ),
//                     decoration: BoxDecoration(
//                       color: isDarkMode ? Colors.black26 : Colors.grey[100],
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     child: Text(
//                       note,
//                       style: TextStyle(
//                         fontSize: 12,
//                         fontStyle: FontStyle.italic,
//                         color: isDarkMode ? Colors.white70 : Colors.black87,
//                       ),
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
