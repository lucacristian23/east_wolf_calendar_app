import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/components.dart/components.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DayCard extends StatelessWidget {
  final DateTime date;
  final ThemeData theme;
  final bool isDarkMode;
  final Color cardColor;
  final Color textColor;
  final VoidCallback onTap;

  const DayCard({
    super.key,
    required this.date,
    required this.theme,
    required this.isDarkMode,
    required this.cardColor,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dayName = DateFormat('EEEE').format(date);
    final dayNumber = DateFormat('d').format(date);
    final monthName = DateFormat('MMM').format(date);

    final isToday = DateTime.now().day == date.day &&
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
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                // Date Column
                Container(
                  // ⭐️ FIXED WIDTH: Ensures single (9) and double (10) digits take same space
                  width: 62, 
                  padding: const EdgeInsets.symmetric(vertical: 8), // Removed horizontal padding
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
                                  ? const Color.fromARGB(179, 153, 39, 39)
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
                            .where('dateString', isEqualTo: DateFormat('yyyy-MM-dd').format(date))
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                            return Row(
                              children: [
                                Icon(
                                  Icons.people_outline_rounded,
                                  size: 16,
                                  color: isDarkMode ? Colors.white54 : Colors.grey,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "No one yet",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDarkMode ? Colors.white54 : Colors.grey,
                                  ),
                                ),
                              ],
                            );
                          }

                          final docs = snapshot.data!.docs;
                          final count = docs.length;
                          
                          return Row(
                            children: [
                              AvatarPreviewStack(
                                docs: docs, 
                                maxAvatars: 3, 
                                totalCount: count,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "$count going",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: isDarkMode ? Colors.white70 : Colors.grey[800],
                                ),
                              ),
                            ],
                          );
                        }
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