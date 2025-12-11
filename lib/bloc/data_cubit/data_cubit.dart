import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class DataCubit extends Cubit<List<Holiday>> {
  DataCubit() : super([]);

  // ⭐️ UPDATED: Changed from void to Future<void> so it can be awaited
  Future<void> updateData(List<Holiday> data) async => emit(data);

  // 1. ADD HOLIDAY
  Future<String?> addHoliday({
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    // 1. Capture Current State (For Rollback)
    final previousState = [...state];

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return "No logged-in user.";

      // 2. Create Temporary Item (Optimistic)
      final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
      final tempHoliday = Holiday(
        id: tempId,
        startDate: startDate,
        endDate: endDate,
        reason: reason.trim(),
        isReviewed: false,
        isApproved: false,
      );

      // 3. OPTIMISTIC UPDATE
      emit([...state, tempHoliday]);

      // A. Fetch User Profile
      final userDocRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
      final userSnapshot = await userDocRef.get();
      final userData = userSnapshot.data();
      
      final firstName = userData?['firstName'] ?? '';
      final lastName = userData?['lastName'] ?? '';

      // B. Calculate Duration
      final daysRequested = endDate.difference(startDate).inDays + 1;

      // C. Save to Firestore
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

      // D. Update User Counter
      await userDocRef.update({
        'daysTaken': FieldValue.increment(daysRequested),
      });

      // 5. SUCCESS: Swap Temp ID for Real ID
      final realHoliday = tempHoliday.copyWith(id: docRef.id);
      
      final updatedList = state.map((h) {
        return h.id == tempId ? realHoliday : h;
      }).toList();

      emit(updatedList);

      return null; 
    } catch (e) {
      // 6. FAILURE: Rollback
      emit(previousState);
      return "Error adding holiday: $e";
    }
  }

  // 2. REMOVE HOLIDAY (Renamed from deleteHoliday as requested)
  Future<String?> removeHoliday(Holiday holiday) async {
    final previousState = [...state];

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return "No logged-in user.";

      // Optimistic Update: Remove immediately
      emit(state.where((h) => h.id != holiday.id).toList());

      final daysToRestore = holiday.endDate.difference(holiday.startDate).inDays + 1;

      // Delete from Holidays Collection
      await FirebaseFirestore.instance
          .collection('holidays')
          .doc(holiday.id)
          .delete();

      // Decrement User Counter
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'daysTaken': FieldValue.increment(-daysToRestore),
      });

      return null;
    } catch (e) {
      // Rollback on failure
      emit(previousState);
      return "Error deleting holiday: $e";
    }
  }

  // 3. EDIT HOLIDAY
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
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return "No logged-in user.";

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

      final oldDays = originalHoliday.endDate.difference(originalHoliday.startDate).inDays + 1;
      final newDays = end.difference(start).inDays + 1;
      final difference = newDays - oldDays;

      await FirebaseFirestore.instance
          .collection('holidays')
          .doc(originalHoliday.id)
          .update({
        'startDate': start.toIso8601String(),
        'endDate': end.toIso8601String(),
        'reason': updatedReason,
      });

      if (difference != 0) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
          'daysTaken': FieldValue.increment(difference),
        });
      }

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

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final userData = userDoc.data();
      final firstName = userData?['firstName'] ?? '';
      final lastName = userData?['lastName'] ?? '';
      final avatarUrl = userData?['avatarUrl'];

      final dateString = DateFormat('yyyy-MM-dd').format(date);
      final docId = '${user.uid}_$dateString';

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

      return null;
    } catch (e) {
      return "Failed to announce presence: $e";
    }
  }

  // ⭐️ UPDATED: Helper Methods (Changed to Future<void> async)
  Future<void> updateHolidayAtIndex(int index, Holiday updatedHoliday) async {
    final updatedList = [...state];
    updatedList[index] = updatedHoliday;
    emit(updatedList);
  }

  // Removed redundant removeHoliday helper since we have the async removeHoliday above
      
  Future<void> updateHoliday(Holiday updatedHoliday) async {
    emit(
      state.map((h) {
        return h.id == updatedHoliday.id ? updatedHoliday : h;
      }).toList(),
    );
  }
}