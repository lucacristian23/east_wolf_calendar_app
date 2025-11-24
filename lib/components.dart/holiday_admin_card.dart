import 'package:east_wolf_calendar_app/domain/models/holiday_record.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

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
    // Determine background color based on status
    Color backgroundColor;
    if (!holiday.isReviewed) {
      backgroundColor = Colors.blue.shade100; // pending
    } else if (holiday.isApproved) {
      backgroundColor = Colors.green.shade100; // approved
    } else {
      backgroundColor = Colors.red.shade100; // rejected
    }

    final startStr =
        '${holiday.startDate.day}/${holiday.startDate.month}/${holiday.startDate.year}';
    final endStr =
        '${holiday.endDate.day}/${holiday.endDate.month}/${holiday.endDate.year}';

    return Slidable(
      key: ValueKey(holiday.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.5,
        children: [
          // Approve
          SlidableAction(
            onPressed: (_) => onApprove(holiday),
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            icon: Icons.check_circle,
          ),

          //  Reject
          SlidableAction(
            onPressed: (_) => onReject(holiday),
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.cancel,
          ),
        ],
      ),
      child: Container(
        width: double.infinity,
        height: 80,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // 🧍 User ID
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'User: ${holiday.email}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    holiday.reason,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            //  Dates
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'From: $startStr',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                Text(
                  'To: $endStr',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
