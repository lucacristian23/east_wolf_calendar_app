import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/components.dart/holiday_admin_card.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday_record.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:flutter/material.dart';

class AllHolidaysAdminBox extends StatefulWidget {
  final List<HolidayRecord> data;
  final Color backgroundColorCard;

  const AllHolidaysAdminBox({
    super.key,
    required this.data,
    required this.backgroundColorCard,
  });

  @override
  State<AllHolidaysAdminBox> createState() => _AllHolidaysAdminBoxState();
}

class _AllHolidaysAdminBoxState extends State<AllHolidaysAdminBox> {
  void approveHoliday(HolidayRecord holiday) async {
    try {
      // 1. Update document in Firestore
      await FirebaseFirestore.instance
          .collection('holidays')
          .doc(holiday.id)
          .update({'isReviewed': true, 'isApproved': true});

      // 2. Update local state safely
      if (!mounted) return;

      setState(() {
        final index = widget.data.indexWhere((h) => h.id == holiday.id);
        if (index != -1) {
          widget.data[index] = HolidayRecord(
            id: holiday.id,
            userId: holiday.userId,
            email: holiday.email,
            firstName: holiday.firstName,
            lastName: holiday.lastName,
            startDate: holiday.startDate,
            endDate: holiday.endDate,
            reason: holiday.reason,
            isReviewed: true,
            isApproved: true,
          );
        }
      });

      // 3. Show success message
      showInstantSnackBar(context, '✅ Holiday approved for ${holiday.email}!', backgroundColor: Colors.green);
    } catch (e) {
      if (!mounted) return;
      showInstantSnackBar(context, '❌ Error approving holiday: $e', backgroundColor: Colors.red);
    }
  }

  void rejectHoliday(HolidayRecord holiday) async {
    try {
      // 1. Update the document in Firestore
      await FirebaseFirestore.instance
          .collection('holidays')
          .doc(holiday.id)
          .update({'isReviewed': true, 'isApproved': false});

      // 2. Update UI and show feedback
      if (!mounted) return;

      setState(() {
        final index = widget.data.indexWhere((h) => h.id == holiday.id);
        if (index != -1) {
          widget.data[index] = HolidayRecord(
            id: holiday.id,
            userId: holiday.userId,
            email: holiday.email,
            firstName: holiday.firstName,
            lastName: holiday.lastName,
            startDate: holiday.startDate,
            endDate: holiday.endDate,
            reason: holiday.reason,
            isReviewed: true,
            isApproved: false,
          );
        }
      });

      showInstantSnackBar(context, '🚫 Holiday rejected for ${holiday.email}!', backgroundColor: Colors.red);
    } catch (e) {
      if (!mounted) return;
      showInstantSnackBar(context, '❌ Error rejecting holiday: $e' , backgroundColor: Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Create a reversed copy of the data so original list isn't modified
    final reversedData = widget.data.reversed.toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // ⭐️ FIX: Use the passed parameter instead of hardcoded Colors.grey[100]
        color: widget.backgroundColorCard,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...reversedData.map(
            (h) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: HolidayAdminCard(
                holiday: h,
                onApprove: approveHoliday,
                onReject: rejectHoliday,
              ),
            ),
          ),
        ],
      ),
    );
  }
}