import 'package:appwrite/appwrite.dart';
import 'package:east_wolf_calendar_app/app/config/environment.dart';
import 'package:east_wolf_calendar_app/app/routing/app_router.dart';
import 'package:east_wolf_calendar_app/components.dart/holiday_admin_card.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday_record.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils.dart/snackbar_utils.dart';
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
  final databases = Databases(client);

  try {
    // 1️⃣ Perform async work (no UI or context usage here)
    await databases.updateDocument(
      databaseId: Environment.databaseId,
      collectionId: Environment.collectionId,
      documentId: holiday.id,
      data: {
        'isReviewed': true,
        'isApproved': true,
      },
    );

    // 2️⃣ Update local state (safe, since we're back in UI thread)
    if (!mounted) return; // ✅ ensures context is still valid

    setState(() {
      final index = widget.data.indexWhere((h) => h.id == holiday.id);
      if (index != -1) {
        widget.data[index] = HolidayRecord(
          id: holiday.id,
          userId: holiday.userId,
          email: holiday.email,
          startDate: holiday.startDate,
          endDate: holiday.endDate,
          reason: holiday.reason,
          isReviewed: true,
          isApproved: true,
        );
      }
    });

    // 3️⃣ Show success message (safe because we checked mounted)
    // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(content: Text('✅ Holiday approved for ${holiday.email}!')),
    // );
     showInstantSnackBar(
    context,
    '✅ Holiday approved for ${holiday.email}!',
  );
  } catch (e) {
    if (!mounted) return; // ✅ again guard context usage
    // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(content: Text('❌ Error approving holiday: $e')),
    // );
    showInstantSnackBar(
    context,
    '❌ Error approving holiday: $e',
  );
  }
}


  void rejectHoliday(HolidayRecord holiday) async {
  final databases = Databases(client); // Use your global Appwrite client
  try {
    // Update the document in Appwrite
    await databases.updateDocument(
      databaseId: Environment.databaseId,
      collectionId: Environment.collectionId,
      documentId: holiday.id,
      data: {
        'isReviewed': true,
        'isApproved': false,
      },
    );

    // Update UI and show feedback
    setState(() {

final index = widget.data.indexWhere((h) => h.id == holiday.id);
      if (index != -1) {
        widget.data[index] = HolidayRecord(
          id: holiday.id,
          userId: holiday.userId,
          email: holiday.email,
          startDate: holiday.startDate,
          endDate: holiday.endDate,
          reason: holiday.reason,
          isReviewed: true,
          isApproved: false,
        );
      }



      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('🚫 Holiday rejected for ${holiday.email}!')),
      );
    });
  } catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('❌ Error rejecting holiday: $e')),
    );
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
