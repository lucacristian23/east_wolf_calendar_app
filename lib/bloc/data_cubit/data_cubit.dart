import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        return "No logged-in user.";
      }

      // SAVE TO FIRESTORE
      final docRef = await FirebaseFirestore.instance
          .collection('holidays')
          .add({
        'userId': user.uid,
        'email': user.email ?? '',
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'reason': reason.trim(),
        'isReviewed': false,
        'isApproved': false,
      });

      // UPDATE LOCAL CUBIT STATE
      final newHoliday = Holiday(
        id: docRef.id,
        startDate: startDate,
        endDate: endDate,
        reason: reason.trim(),
      );

      emit([...state, newHoliday]);
      return null; // null = success
    } catch (e) {
      return "Error adding holiday: $e";
    }
  }


 // DELETE a holiday (Firestore + Local State)
Future<String?> removeHoliday(Holiday holiday) async {
  try {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return "No logged-in user.";
    }

    // ---- DELETE FROM FIRESTORE ----
    await FirebaseFirestore.instance
        .collection('holidays')
        .doc(holiday.id)
        .delete();

    // ---- REMOVE LOCALLY ----
    emit(
      state.where((h) => h.id != holiday.id).toList(),
    );

    return null; // success
  } catch (e) {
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
    required List<Holiday> pastHolidays, // Needed to check total limit
  }) async {
    try {
      // 1. Parse Dates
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

      // 2. Validate Dates
      if (start.isAfter(end)) {
        return 'Start date cannot be after end date.';
      }

      final today = DateTime.now();
      if (start.isBefore(DateTime(today.year, today.month, today.day))) {
        return 'Start date cannot be in the past.';
      }

      // 3. Check Limit (21 Days)
      int calculateDays(List<Holiday> list) => list.fold(
          0,
          (sum, h) =>
              sum + h.endDate.difference(h.startDate).inDays + 1);

      // Calculate days used by FUTURE holidays (excluding the one being edited)
      final otherFutureHolidays =
          state.where((h) => h.id != originalHoliday.id).toList();
      final futureDays = calculateDays(otherFutureHolidays);

      // Calculate days used by PAST holidays
      final pastDays = calculateDays(pastHolidays);

      // Days for the NEW edited holiday
      final newHolidayDays = end.difference(start).inDays + 1;

      if (futureDays + pastDays + newHolidayDays > 21) {
        return 'Editing this holiday would exceed your available holidays.';
      }

      // 4. Update Firestore
      await FirebaseFirestore.instance
          .collection('holidays')
          .doc(originalHoliday.id)
          .update({
        'startDate': start.toIso8601String(),
        'endDate': end.toIso8601String(),
        'reason': updatedReason,
      });

      // 5. Update Local State
      final updatedHoliday = originalHoliday.copyWith(
        startDate: start,
        endDate: end,
        reason: updatedReason,
      );

      final index = state.indexWhere((h) => h.id == originalHoliday.id);
      if (index != -1) {
        final updatedList = [...state];
        updatedList[index] = updatedHoliday;
        emit(updatedList);
      }

      return null; // Success
    } catch (e) {
      return 'Failed to update holiday: $e';
    }
  }




  // Update holiday at an index
  void updateHolidayAtIndex(int index, Holiday updatedHoliday) {
    final updatedList = [...state];
    updatedList[index] = updatedHoliday;
    emit(updatedList);
  }
}
