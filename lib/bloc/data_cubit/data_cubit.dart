import 'package:east_wolf_calendar_app/domain/models/holidays.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DataCubit extends Cubit<List<Holiday>> {
  DataCubit()
      : super([
         
          Holiday(startDate: DateTime(2025, 11, 5), endDate: DateTime(2025, 11, 7)),
         
        ]);

  // Update the whole list
  void updateData(List<Holiday> data) => emit(data);

  // Add a new holiday
  void addHoliday(Holiday holiday) => emit([...state, holiday]);

  // Remove a holiday
  void removeHoliday(Holiday holiday) => emit(
        state.where((h) => h.startDate != holiday.startDate || h.endDate != holiday.endDate).toList(),
      );
}