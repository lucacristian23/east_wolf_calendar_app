import 'package:east_wolf_calendar_app/domain/models/holidays.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PastDataCubit extends Cubit<List<Holiday>> {
  PastDataCubit() : super([ Holiday(startDate: DateTime(2025, 8, 7), endDate: DateTime(2025, 8, 20) , reason: 
          'test', id: 'dq'),
      Holiday(startDate: DateTime(2025, 7, 2), endDate: DateTime(2025, 7, 9), reason: 
          'test', id: 'dq'),
      Holiday(startDate: DateTime(2025, 5, 29), endDate: DateTime(2025, 6, 3), reason: 
          'test', id: 'dq')]);

  void addHoliday(Holiday holiday) => emit([...state, holiday]);

  void removeHoliday(Holiday holiday) => emit(
        state.where((h) => h.startDate != holiday.startDate || h.endDate != holiday.endDate).toList(),
      );
}