import 'package:east_wolf_calendar_app/domain/models/holiday_record.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';

class HolidayAdminCard extends StatelessWidget {
  final HolidayRecord holiday;
  final void Function(HolidayRecord) onApprove;
  final void Function(HolidayRecord) onReject;

  const HolidayAdminCard({
    super.key,
    required this.holiday,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // 1. Text Colors
    Color textColor = isDarkMode ? Colors.white : Colors.black87;
    Color subTextColor = isDarkMode ? Colors.white70 : Colors.black54;

    // 2. Status Colors & Icon
    Color statusColor;
    IconData statusIcon;
    String statusText;

    if (!holiday.isReviewed) {
      // Pending
      statusColor = isDarkMode
          ? const Color(0xFF5C6BC0) // Lighter Indigo for visibility
          : const Color(0xFF1976D2); // Standard Blue
      statusIcon = Icons.hourglass_empty;
      statusText = 'Pending';
    } else if (holiday.isApproved) {
      // Approved
      statusColor = isDarkMode
          ? const Color(0xFF26A69A) // Teal 400
          : const Color(0xFF388E3C); // Green 700
      statusIcon = Icons.check_circle;
      statusText = 'Approved';
    } else {
      // Rejected
      statusColor = isDarkMode
          ? const Color(0xFFEF5350) // Red 400
          : const Color(0xFFD32F2F); // Red 700
      statusIcon = Icons.cancel;
      statusText = 'Rejected';
    }

    // 3. Card Background (Distinct from Scaffold background)
    final cardColor = isDarkMode ? const Color(0xFF38383A) : Colors.white;

    final startStr = DateFormat('dd MMM yyyy').format(holiday.startDate);
    final endStr = DateFormat('dd MMM yyyy').format(holiday.endDate);
    final days = holiday.endDate.difference(holiday.startDate).inDays + 1;

    return Slidable(
      key: ValueKey(holiday.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.5,
        children: [
          CustomSlidableAction(
            onPressed: (_) => onApprove(holiday),
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: EdgeInsets.zero,
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 20),
                SizedBox(height: 2),
                Text(
                  'Approve',
                  style: TextStyle(fontSize: 10),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          CustomSlidableAction(
            onPressed: (_) => onReject(holiday),
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: EdgeInsets.zero,
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cancel, size: 20),
                SizedBox(height: 2),
                Text(
                  'Reject',
                  style: TextStyle(fontSize: 10),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Status Strip
            Container(
              width: 6,
              height: 120,
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
            ),

            // Main Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: User & Status Badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                Icons.account_circle,
                                size: 20,
                                color: subTextColor,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  holiday.firstName + ' ' + holiday.lastName,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Status Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: statusColor.withOpacity(0.5),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                statusIcon,
                                size: 12,
                                color: statusColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                statusText,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: statusColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Reason
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.notes,
                            size: 18,
                            color: subTextColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            holiday.reason.isEmpty
                                ? "No reason provided"
                                : holiday.reason,
                            style: TextStyle(
                              fontSize: 14,
                              color: textColor,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Divider(
                      color: subTextColor.withOpacity(0.2),
                      height: 1,
                    ),
                    const SizedBox(height: 12),

                    // Dates & Duration
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 16,
                              color: subTextColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '$startStr - $endStr',
                              style: TextStyle(
                                fontSize: 13,
                                color: subTextColor,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isDarkMode
                                ? Colors.white10
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$days Days',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
