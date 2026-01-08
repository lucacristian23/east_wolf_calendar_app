import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';


class DataCubit extends Cubit<List<Holiday>> {
  DataCubit() : super([]);

  // Update whole list
  Future<void> updateData(List<Holiday> data) async => emit(data);

  // 1. ADD HOLIDAY
  Future<String?> addHoliday({
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    final previousState = [...state];

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return "No logged-in user.";

      // 1. Optimistic Update
      final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
      final tempHoliday = Holiday(
        id: tempId,
        startDate: startDate,
        endDate: endDate,
        reason: reason.trim(),
        isReviewed: false,
        isApproved: false,
      );
      emit([...state, tempHoliday]);

      // 2. Fetch User Profile
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final userData = userDoc.data();
      final firstName = userData?['firstName'] ?? '';
      final lastName = userData?['lastName'] ?? '';

      // 3. Save to Firestore
      final docRef = await FirebaseFirestore.instance.collection('holidays').add({
        'userId': user.uid,
        'email': user.email ?? '',
        'firstName': firstName,
        'lastName': lastName,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'reason': reason.trim(),
        'isReviewed': false,
        'isApproved': false,
      });

      // 4. Swap ID
      final realHoliday = tempHoliday.copyWith(id: docRef.id);
      final updatedList = state.map((h) => h.id == tempId ? realHoliday : h).toList();
      emit(updatedList);

      return null; 
    } catch (e) {
      emit(previousState);
      return "Error adding holiday: $e";
    }
  }

  // 2. REMOVE HOLIDAY
  Future<String?> removeHoliday(Holiday holiday) async {
    final previousState = [...state];

    try {
      // Optimistic
      emit(state.where((h) => h.id != holiday.id).toList());

      // DB Delete
      await FirebaseFirestore.instance
          .collection('holidays')
          .doc(holiday.id)
          .delete();

      return null;
    } catch (e) {
      emit(previousState);
      return "Error deleting holiday: $e";
    }
  }

  // 3. EDIT HOLIDAY (⭐️ CORRECTED LOGIC)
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
    final previousState = [...state];

    try {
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

      // ⭐️ FIX: Updated Helper to IGNORE Rejected holidays
      int calculateDays(List<Holiday> list) => list.fold(0, (sum, h) {
            // If Reviewed AND Not Approved -> Rejected. Skip it.
            if (h.isReviewed && !h.isApproved) {
              return sum; 
            }
            return sum + h.endDate.difference(h.startDate).inDays + 1;
          });

      // 1. Calculate future days taken (excluding the one we are editing)
      final otherFutureHolidays = state.where((h) => h.id != originalHoliday.id).toList();
      final futureDays = calculateDays(otherFutureHolidays);

      // 2. Calculate past days taken
      final pastDays = calculateDays(pastHolidays);

      // 3. Calculate new duration
      final newHolidayDays = end.difference(start).inDays + 1;

      // 4. Final Check
      // (This should theoretically pass if the UI check passed, but it's good to double-check)
      if (futureDays + pastDays + newHolidayDays > 21) {
        return 'Editing this holiday would exceed your available holidays.';
      }

      // Update Firestore
      await FirebaseFirestore.instance
          .collection('holidays')
          .doc(originalHoliday.id)
          .update({
        'startDate': start.toIso8601String(),
        'endDate': end.toIso8601String(),
        'reason': updatedReason,
        // Reset status to pending on edit
        'isReviewed': false,
        'isApproved': false,
      });

      // Update Local State
      final updatedHoliday = originalHoliday.copyWith(
        startDate: start,
        endDate: end,
        reason: updatedReason,
        isReviewed: false,
        isApproved: false,
      );

      final index = state.indexWhere((h) => h.id == originalHoliday.id);
      if (index != -1) {
        final updatedList = [...state];
        updatedList[index] = updatedHoliday;
        emit(updatedList);
      }

      return null;
    } catch (e) {
      emit(previousState);
      return 'Failed to update holiday: $e';
    }
  }

  // 4. SUBMIT OFFICE PRESENCE
  Future<String?> submitOfficePresence({
    required DateTime date,
    required TimeOfDay time,
    required String note,
    required BuildContext context,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return "No user logged in";

      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final userData = userDoc.data();
      final firstName = userData?['firstName'] ?? '';
      final lastName = userData?['lastName'] ?? '';
      final avatarUrl = userData?['avatarUrl'];

      final dateString = DateFormat('yyyy-MM-dd').format(date);
      final docId = '${user.uid}_$dateString';

      await FirebaseFirestore.instance.collection('office_presence').doc(docId).set({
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

      return null; 
    } catch (e) {
      return "Failed to announce presence: $e";
    }
  }

  // Helper Methods
  Future<void> updateHolidayAtIndex(int index, Holiday updatedHoliday) async {
    final updatedList = [...state];
    updatedList[index] = updatedHoliday;
    emit(updatedList);
  }
      
  Future<void> updateHoliday(Holiday updatedHoliday) async {
    emit(
      state.map((h) {
        return h.id == updatedHoliday.id ? updatedHoliday : h;
      }).toList(),
    );
  }
}