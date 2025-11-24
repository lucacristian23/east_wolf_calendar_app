import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/models/holiday.dart';
import 'holiday_card.dart';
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
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // 1. PENDING (Blue/Indigo)
    if (!holiday.isReviewed) {
      return isDarkMode 
          ? const Color(0xFF283593) // Deep Indigo (Dark Mode) - Fits purple background well
          : const Color.fromARGB(255, 183, 204, 229); // Soft Crisp Blue (Light Mode)
    }
    
    // 2. APPROVED (Green/Teal)
    if (holiday.isApproved) {
      return isDarkMode 
          ? const Color(0xFF00695C) // Rich Teal (Dark Mode) - Better contrast than forest green
          : const Color.fromARGB(255, 159, 229, 176); // Soft Mint Green (Light Mode)
    }
    
    // 3. REJECTED (Red/Ruby)
    return isDarkMode 
        ? const Color(0xFF880E4F) // Deep Ruby/Burgundy (Dark Mode) - Looks premium on purple
        : const Color.fromARGB(255, 244, 165, 165); // Soft Rose (Light Mode)
  }
  /// Delete a holiday from Appwrite and update the proper cubit
  Future<void> deleteHoliday(BuildContext context, Holiday holiday) async {
    try {
      // Prevent deleting approved holidays
      if (holiday.isApproved) {
        showInstantSnackBar(context, 'Holiday deleted!');
        return;
      }

      // Delete from Firestore
      await FirebaseFirestore.instance
          .collection('holidays')
          .doc(holiday.id)
          .delete();

      // Remove from the correct cubit
      if (widget.title.contains('Future')) {
        context.read<DataCubit>().removeHoliday(holiday);
      } else {
        context.read<PastDataCubit>().removeHoliday(holiday);
      }

      showInstantSnackBar(context, 'Holiday deleted!');

      if (widget.onHolidayDeleted != null) {
        await widget.onHolidayDeleted!();
      }
    } catch (e) {
      showInstantSnackBar(context, 'Failed to delete holiday: $e');
    }
  }

  @override
  Widget build(BuildContext context) {

final isDarkMode =  Theme.of(context).brightness == Brightness.dark;

    if (widget.data.isEmpty) {
      return const Center(child: Text('No holidays booked.'));
    }

    // Show only last 2 holidays
    final displayedHolidays = widget.data.length > 2
        ? widget.data
              .sublist(widget.data.length - 2)
              .reversed
              .toList() // reverse the last 2
        : widget.data.reversed
              .toList(); // if 2 or fewer, also show most recent first

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.backgroundColorCard,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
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
  style: TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color:  isDarkMode
        ? const Color.fromARGB(255, 238, 234, 234)
        : const Color.fromARGB(255, 0, 0, 0),
  ),
),
              TextButton(
                onPressed: () => context.pushNamed(widget.routeName),
                child:  Text(
                  'See all',
                  style: TextStyle(fontSize: 16,  color:  isDarkMode
        ? const Color.fromARGB(255, 238, 234, 234)
        : const Color.fromARGB(255, 0, 0, 0),),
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
