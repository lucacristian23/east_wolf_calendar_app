
import 'package:appwrite/appwrite.dart';
import 'package:east_wolf_calendar_app/app/config/environment.dart';
import 'package:east_wolf_calendar_app/app/routing/routing.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/models/holiday.dart'; // Your Holiday model
import 'holiday_card.dart'; // The individual HolidayCard widget
import 'package:go_router/go_router.dart';

class HolidaysBox extends StatelessWidget {
  final String title; // e.g., 'Future Days Off' or 'Past Holidays'
  final List<Holiday> data;
  final String routeName;
  final Color backgroundColorCard;

  // Optional callback when a holiday is deleted
  final Future<void> Function()? onHolidayDeleted;

  const HolidaysBox({
    super.key,
    required this.title,
    required this.data,
    required this.routeName,
    required this.backgroundColorCard,
    this.onHolidayDeleted,
  });

  /// Determine the background color of a HolidayCard based on its review status
  Color _getHolidayCardColor(Holiday holiday) {
    if (!holiday.isReviewed) return Colors.blue.shade100; // Not reviewed
    if (holiday.isApproved) return Colors.green.shade100; // Approved
    return Colors.red.shade100; // Rejected
  }

  /// Delete holiday from Appwrite and remove from cubit
  Future<void> deleteHoliday(BuildContext context, Holiday holiday) async {
  try {
    final databases = Databases(client);

    // 1️⃣ Delete from Appwrite
    await databases.deleteDocument(
      databaseId: Environment.databaseId,
      collectionId: Environment.collectionId,
      documentId: holiday.id,
    );

    // 2️⃣ Remove from the appropriate cubit
    if (title.contains('Future')) {
      context.read<DataCubit>().removeHoliday(holiday);
    } else if (title.contains('Past')) {
      context.read<PastDataCubit>().removeHoliday(holiday);
    } else {
      // Fallback: remove from DataCubit
      context.read<DataCubit>().removeHoliday(holiday);
    }

    // 3️⃣ Feedback
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Holiday deleted!')),
    );

    // 4️⃣ Optional parent callback
    if (onHolidayDeleted != null) {
      await onHolidayDeleted!();
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to delete holiday: $e')),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text('No holidays booked.'));
    }

    final displayedHolidays = data.length > 2 ? data.sublist(data.length - 2) : data;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColorCard,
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
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () => context.pushNamed(routeName),
                child: const Text(
                  'See all',
                  style: TextStyle(fontSize: 14, color: Colors.blue),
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
                onDelete: (holiday) => deleteHoliday(context, holiday),
                backgroundColor: _getHolidayCardColor(h),
              ),
            );
          }),
        ],
      ),
    );
  }
}