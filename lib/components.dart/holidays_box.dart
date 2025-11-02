
import 'package:appwrite/appwrite.dart';
import 'package:east_wolf_calendar_app/app/config/environment.dart';
import 'package:east_wolf_calendar_app/app/routing/routing.dart';
import 'package:flutter/material.dart';
import '../domain/models/holidays.dart'; // Your Holiday model
import 'holiday_card.dart'; // The individual HolidayCard widget
import 'package:go_router/go_router.dart';

class HolidaysBox extends StatefulWidget {
  final String title; // e.g., 'Future Days Off' or 'Past Holidays'
  final List<Holiday> data;
  final String routeName;
  final Color backgroundColorCard;

  const HolidaysBox({
    super.key,
    required this.title,
    required this.data,
    required this.routeName,
    required this.backgroundColorCard,
  });

  @override
  State<HolidaysBox> createState() => _HolidaysBoxState();
}

class _HolidaysBoxState extends State<HolidaysBox> {
  /// Delete holiday from Appwrite and local state
  void deleteHoliday(Holiday holiday) async {
    try {
      // print(holiday.id);
      final databases = Databases(client);

      // 1️⃣ Delete from Appwrite
      await databases.deleteDocument(
        databaseId: Environment.databaseId,
        collectionId: Environment.collectionId,
        documentId: holiday.id,
      );
setState(() {
        widget.data.removeWhere((h) => h.id == holiday.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Holiday deleted!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete holiday: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Take the last 2 holidays (most recent)
    final displayedHolidays = widget.data.length > 2
        ? widget.data.sublist(widget.data.length - 2)
        : widget.data;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              // See all button
              TextButton(
                onPressed: () {
                  context.pushNamed(widget.routeName);
                },
                child: const Text(
                  'See all',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.blue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Holiday cards list (most recent 2)
          ...displayedHolidays.map(
            (h) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: HolidayCard(
                holiday: h,
                onDelete: deleteHoliday,
                backgroundColor: widget.backgroundColorCard,
              ),
            ),
          ),
        ],
      ),
    );
  }
}