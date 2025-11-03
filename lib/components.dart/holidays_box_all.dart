import 'package:appwrite/appwrite.dart';
import 'package:east_wolf_calendar_app/app/config/environment.dart';
import 'package:east_wolf_calendar_app/app/routing/routing.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:flutter/material.dart';
import 'holiday_card.dart';

class AllHolidaysBox extends StatefulWidget {
  final List<Holiday> data;

  const AllHolidaysBox({
    super.key,
    required this.data,
  });

  @override
  State<AllHolidaysBox> createState() => _AllHolidaysBoxState();
}

class _AllHolidaysBoxState extends State<AllHolidaysBox> {
  /// Delete holiday from Appwrite and local state
  void deleteHoliday(Holiday holiday) async {
    try {
      final databases = Databases(client);

      // Delete from Appwrite
      await databases.deleteDocument(
        databaseId: Environment.databaseId,
        collectionId: Environment.collectionId,
        documentId: holiday.id,
      );

      // Update local state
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

  /// Determine the color of a holiday card based on its status
  Color _getHolidayCardColor(Holiday holiday) {
    if (!holiday.isReviewed) return Colors.blue.shade100; // Not reviewed
    if (holiday.isApproved) return Colors.green.shade100; // Approved
    return Colors.red.shade100; // Rejected
  }

  @override
  Widget build(BuildContext context) {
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
        children: widget.data.map((h) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: HolidayCard(
              holiday: h,
              onDelete: deleteHoliday,
              backgroundColor: _getHolidayCardColor(h),
            ),
          );
        }).toList(),
      ),
    );
  }
}
