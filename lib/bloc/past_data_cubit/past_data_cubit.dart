import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PastDataCubit extends Cubit<List<Holiday>> {
  PastDataCubit() : super([]);

  // Update the whole list
  void updateData(List<Holiday> data) => emit(data);

  // Add a new holiday
  void addHoliday(Holiday holiday) => emit([...state, holiday]);

  // Remove a holiday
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
  void updateHolidayAtIndex(int index, Holiday updatedHoliday) {
    final updatedList = List<Holiday>.from(state);
    updatedList[index] = updatedHoliday;
    emit(updatedList);
  }
}
