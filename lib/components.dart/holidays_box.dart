
import 'package:appwrite/appwrite.dart';
import 'package:east_wolf_calendar_app/app/config/environment.dart';
import 'package:east_wolf_calendar_app/app/routing/routing.dart';
import 'package:flutter/material.dart';
import '../domain/models/holiday.dart'; // Your Holiday model
import 'holiday_card.dart'; // The individual HolidayCard widget
import 'package:go_router/go_router.dart';

class HolidaysBox extends StatefulWidget {
  final String title; // e.g., 'Future Days Off' or 'Past Holidays'
  final List<Holiday> data;
  final String routeName;
  final Color backgroundColorCard;

  // Callback to notify parent when a holiday is deleted
  final Future<void> Function()? onHolidayDeleted;

  const HolidaysBox({
    super.key,
    required this.title,
    required this.data,
    required this.routeName,
    required this.backgroundColorCard,
    this.onHolidayDeleted,
  });

  @override
  State<HolidaysBox> createState() => _HolidaysBoxState();
}

class _HolidaysBoxState extends State<HolidaysBox> {
  /// Fetch the latest holidays from Appwrite database
  Future<List<Holiday>> fetchLatestHolidays() async {
    try {
      final databases = Databases(client);
      final result = await databases.listDocuments(
        databaseId: Environment.databaseId,
        collectionId: Environment.collectionId,
      );

      return result.documents.map((doc) {
        return Holiday.fromMap(doc.data, doc.$id);
      }).toList();
    } catch (e) {
      debugPrint('Error fetching holidays: $e');
      return [];
    }
  }

  /// Determine the background color of a HolidayCard based on its review status
  Color _getHolidayCardColor(Holiday holiday) {
    if (!holiday.isReviewed) return Colors.blue.shade100; // Not reviewed
    if (holiday.isApproved) return Colors.green.shade100; // Approved
    return Colors.red.shade100; // Rejected
  }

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

      // Notify parent to refresh totals / UI
      if (widget.onHolidayDeleted != null) {
        await widget.onHolidayDeleted!();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete holiday: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Holiday>>(
      future: fetchLatestHolidays(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Text('Error loading holidays: ${snapshot.error}');
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text('No holidays found.');
        }

        final holidays = snapshot.data!;
        final displayedHolidays = holidays.length > 2
            ? holidays.sublist(holidays.length - 2)
            : holidays;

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
              // Header row: Title + See All button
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
              ...displayedHolidays.map((h) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: HolidayCard(
                    holiday: h,
                    onDelete: deleteHoliday,
                    backgroundColor: _getHolidayCardColor(h),
                  ),
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }
}
