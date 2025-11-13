
import 'package:appwrite/appwrite.dart';
import 'package:east_wolf_calendar_app/app/app.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils.dart/snackbar_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/models/holiday.dart'; // Your Holiday model
import 'holiday_card.dart'; // The individual HolidayCard widget
import 'package:go_router/go_router.dart';

class HolidaysBox extends StatefulWidget {
  final String title; // 'Future Days Off' or 'Past Days Off'
  final List<Holiday> data;
  final String routeName;
  final Color backgroundColorCard;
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
  /// Determine the card color based on review/approval status
  Color _getHolidayCardColor(Holiday holiday) {
    if (!holiday.isReviewed) return Colors.blue.shade100;
    if (holiday.isApproved) return Colors.green.shade100;
    return Colors.red.shade100;
  }

  /// Delete a holiday from Appwrite and update the proper cubit
  Future<void> deleteHoliday(BuildContext context, Holiday holiday) async {
    try {
    
if (holiday.isApproved) {
   showInstantSnackBar(
    context,
    'Holiday deleted!',
  );
    return; // ✅ stop execution
  }



      final databases = Databases(client);
   
      // Delete from Appwrite
      await databases.deleteDocument(
        databaseId: Environment.databaseId,
        collectionId: Environment.collectionId,
        documentId: holiday.id,
      );
  
      // Remove from the correct cubit
      if (widget.title.contains('Future')) {
        context.read<DataCubit>().removeHoliday(holiday);
      } else {
        context.read<PastDataCubit>().removeHoliday(holiday);
      }
    
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Holiday deleted!')),
      );
    
      // Optional: notify parent to refresh other UI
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
    if (widget.data.isEmpty) {
      return const Center(child: Text('No holidays booked.'));
    }

    // Show only last 2 holidays
   final displayedHolidays = widget.data.length > 2
    ? widget.data.sublist(widget.data.length - 2).reversed.toList() // reverse the last 2
    : widget.data.reversed.toList(); // if 2 or fewer, also show most recent first

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.backgroundColorCard,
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
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () => context.pushNamed(widget.routeName),
                child: const Text(
                  'See all',
                  style: TextStyle(fontSize: 14, color: Colors.blue),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Holiday cards
          ...displayedHolidays.map(
            (h) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: HolidayCard(
                holiday: h,
                onDelete: (holiday) {
                  print('Deleting holiday with id: ${holiday.id}, reason: ${holiday.reason}');
                  deleteHoliday(context, holiday);
                },
                backgroundColor: _getHolidayCardColor(h),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

