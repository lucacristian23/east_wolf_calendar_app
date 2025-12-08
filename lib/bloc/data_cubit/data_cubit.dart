import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class DataCubit extends Cubit<List<Holiday>> {
  DataCubit() : super([]);

  // Update whole list
  void updateData(List<Holiday> data) => emit(data);

  // Add a new holiday (Firestore + Local State)
   Future<String?> addHoliday({
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return "No logged-in user.";

    // 1. Capture Current State (For Rollback)
    final previousState = [...state];

    // 2. Create Temporary Item
    // We use a temp ID so the list can render immediately.
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final tempHoliday = Holiday(
      id: tempId,
      startDate: startDate,
      endDate: endDate,
      reason: reason.trim(),
      isReviewed: false,
      isApproved: false,
    );

    // 3. OPTIMISTIC UPDATE: Emit immediately!
    // The UI will show the new card instantly.
    emit([...state, tempHoliday]);

    try {
      // 4. Perform Async DB Operation
      final docRef = await FirebaseFirestore.instance.collection('holidays').add({
        'userId': user.uid,
        'email': user.email ?? '',
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'reason': reason.trim(),
        'isReviewed': false,
        'isApproved': false,
      });

      // 5. SUCCESS: Swap Temp ID for Real ID
      // We need to find the item with 'tempId' and update it with 'docRef.id'.
      // This ensures that if the user tries to Delete/Edit this item 
      // immediately after adding it, we have the correct DB reference.
      final realHoliday = tempHoliday.copyWith(id: docRef.id);
      
      final updatedList = state.map((h) {
        return h.id == tempId ? realHoliday : h;
      }).toList();

      emit(updatedList); // Silent update (user won't notice a visual change)
      
      return null; // Success
    } catch (e) {
      // 6. FAILURE: Rollback
      // Something went wrong, remove the item from the list.
      emit(previousState);
      return "Error adding holiday: $e";
    }
  }

 // DELETE a holiday (Firestore + Local State)
Future<String?> removeHoliday(Holiday holiday) async {
 // 1. Capture State for Rollback
    final previousState = [...state];

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return "No logged-in user.";

      // 2. OPTIMISTIC UPDATE: Remove immediately
      emit(state.where((h) => h.id != holiday.id).toList());

      // 3. Perform Async DB Operation
      await FirebaseFirestore.instance
          .collection('holidays')
          .doc(holiday.id)
          .delete();

      return null; // Success
    } catch (e) {
      // 4. FAILURE: Rollback (Add it back)
      emit(previousState);
      return "Error deleting holiday: $e";
    }
}


Future<String?> editHoliday({
    required Holiday originalHoliday,
    required TextEditingController startDayController,
    required TextEditingController startMonthController,
    required TextEditingController startYearController,
    required TextEditingController endDayController,
    required TextEditingController endMonthController,
    required TextEditingController endYearController,
    required TextEditingController reasonController,
    required List<Holiday> pastHolidays,
  }) async {
    // 1. Capture State
    final previousState = [...state];

    try {
      // Parse & Validate (Logic remains same)
      final start = DateTime(
        int.parse(startYearController.text),
        int.parse(startMonthController.text),
        int.parse(startDayController.text),
      );
      final end = DateTime(
        int.parse(endYearController.text),
        int.parse(endMonthController.text),
        int.parse(endDayController.text),
      );
      final updatedReason = reasonController.text.trim();

      if (start.isAfter(end)) return 'Start date cannot be after end date.';
      
      final today = DateTime.now();
      if (start.isBefore(DateTime(today.year, today.month, today.day))) {
         return 'Start date cannot be in the past.';
      }

      int calculateDays(List<Holiday> list) => list.fold(
          0, (sum, h) => sum + h.endDate.difference(h.startDate).inDays + 1);

      final otherFutureHolidays = state.where((h) => h.id != originalHoliday.id).toList();
      final futureDays = calculateDays(otherFutureHolidays);
      final pastDays = calculateDays(pastHolidays);
      final newHolidayDays = end.difference(start).inDays + 1;

      if (futureDays + pastDays + newHolidayDays > 21) {
        return 'Editing this holiday would exceed your available holidays.';
      }

      // 2. Create Updated Object
      final updatedHoliday = originalHoliday.copyWith(
        startDate: start,
        endDate: end,
        reason: updatedReason,
      );

      // 3. OPTIMISTIC UPDATE
      final index = state.indexWhere((h) => h.id == originalHoliday.id);
      if (index != -1) {
        final updatedList = [...state];
        updatedList[index] = updatedHoliday;
        emit(updatedList);
      }

      // 4. Async DB Write
      await FirebaseFirestore.instance
          .collection('holidays')
          .doc(originalHoliday.id)
          .update({
        'startDate': start.toIso8601String(),
        'endDate': end.toIso8601String(),
        'reason': updatedReason,
      });

      return null;
    } catch (e) {
      // 5. FAILURE: Rollback
      emit(previousState);
      return 'Failed to update holiday: $e';
    }
  }


Future<String?> submitOfficePresence({
    required DateTime date,
    required TimeOfDay time,
    required String note,
    required BuildContext context, // Needed for TimeOfDay.format, strictly speaking logic shouldn't depend on context but for TimeOfDay it's acceptable in simple apps
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return "No user logged in";

      // 1. Fetch User Profile (Logic moved from UI)
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final userData = userDoc.data();
      final firstName = userData?['firstName'] ?? '';
      final lastName = userData?['lastName'] ?? '';
      final avatarUrl = userData?['avatarUrl'];

      // 2. Prepare Data
      final dateString = DateFormat('yyyy-MM-dd').format(date);
      final docId = '${user.uid}_$dateString';

      // 3. Write to Firestore
      await FirebaseFirestore.instance
          .collection('office_presence')
          .doc(docId)
          .set({
        'userId': user.uid,
        'date': Timestamp.fromDate(date),
        'dateString': dateString,
        'arrivalTime': time.format(context),
        'note': note.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'userFirstName': firstName,
        'userLastName': lastName,
        'userAvatarUrl': avatarUrl,
      });

      return null; // Success
    } catch (e) {
      return "Failed to announce presence: $e";
    }
  }

  // Update holiday at an index
  void updateHolidayAtIndex(int index, Holiday updatedHoliday) {
    final updatedList = [...state];
    updatedList[index] = updatedHoliday;
    emit(updatedList);
  }
}
