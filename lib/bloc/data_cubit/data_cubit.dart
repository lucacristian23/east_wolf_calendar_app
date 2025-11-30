import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:firebase_auth/firebase_auth.dart';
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

  // Update holiday at an index
  void updateHolidayAtIndex(int index, Holiday updatedHoliday) {
    final updatedList = [...state];
    updatedList[index] = updatedHoliday;
    emit(updatedList);
  }
}
