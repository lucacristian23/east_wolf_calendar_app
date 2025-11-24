import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PastDataCubit extends Cubit<List<Holiday>> {
  PastDataCubit() : super([]);

  // Update the whole list
  void updateData(List<Holiday> data) => emit(data);

  // Add a new holiday
  void addHoliday(Holiday holiday) => emit([...state, holiday]);

  // Remove a holiday
  void removeHoliday(Holiday holiday) => emit(
    state
        .where(
          (h) =>
              h.startDate != holiday.startDate || h.endDate != holiday.endDate,
        )
        .toList(),
  );

  void updateHolidayAtIndex(int index, Holiday updatedHoliday) {
    final updatedList = List<Holiday>.from(state);
    updatedList[index] = updatedHoliday;
    emit(updatedList);
  }
}
