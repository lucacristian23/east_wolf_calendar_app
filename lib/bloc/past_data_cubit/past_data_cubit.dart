import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PastDataCubit extends Cubit<List<Holiday>> {
  PastDataCubit() : super([]);

  // Update the whole list
  void updateData(List<Holiday> data) => emit(data);


  // Remove a holiday
 Future<String?> removeHoliday(Holiday holiday) async {
   // 1. Capture State 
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
  void updateHolidayAtIndex(int index, Holiday updatedHoliday) {
    final updatedList = List<Holiday>.from(state);
    updatedList[index] = updatedHoliday;
    emit(updatedList);
  }
}
