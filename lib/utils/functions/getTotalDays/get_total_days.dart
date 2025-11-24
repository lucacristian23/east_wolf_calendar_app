import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

int getTotalDays(BuildContext context) {
    final futureHolidays = context.read<DataCubit>().state;
    final pastHolidays = context.read<PastDataCubit>().state;

    int sumDays(List<Holiday> holidays) => holidays.fold(
      0,
      (sum, h) => sum + h.endDate.difference(h.startDate).inDays + 1,
    );

    return sumDays(futureHolidays) + sumDays(pastHolidays);
  }