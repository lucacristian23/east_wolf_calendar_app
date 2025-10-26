import 'package:east_wolf_calendar_app/models.dart/holidays.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';


class HolidayCard extends StatelessWidget {
  final Holiday holiday;
final void Function(Holiday) onDelete;
  const HolidayCard({super.key, required this.holiday, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    // Format dates as needed (e.g., 2025-10-26)
    final startStr = '${holiday.startDate.day}/${holiday.startDate.month}/${holiday.startDate.year}';
    final endStr = '${holiday.endDate.day}/${holiday.endDate.month}/${holiday.endDate.year}';

    return Slidable(
      key: ValueKey(holiday.startDate.toString() + holiday.endDate.toString()),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.4,
        children: [
          SlidableAction(
            onPressed: (context) => print('Edit holiday ${startStr} - ${endStr}'),
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: 'Edit',
          ),
          SlidableAction(
              onPressed: (_) => onDelete(holiday),
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          bottomLeft: Radius.circular(8),
          topRight: Radius.circular(0),
          bottomRight: Radius.circular(0),
        ),
        child: Container(
          width: double.infinity,
          height: 60,
          color: Colors.grey[300],
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Start date column
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Start',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  Text(
                    startStr,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ],
              ),

              // Off date column
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Off',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  Text(
                    endStr,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}