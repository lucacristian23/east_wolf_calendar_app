import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

int getTotalDays(BuildContext context) {
  final futureHolidays = context.read<DataCubit>().state;
  final pastHolidays = context.read<PastDataCubit>().state;

  int sumDays(List<Holiday> holidays) {
    return holidays.fold(0, (sum, h) {
      // ⭐️ Skip Rejected Holidays
      // If a holiday is reviewed (true) AND NOT approved (false), it is rejected.
      // We should not count these days against the user's quota.
      if (h.isReviewed && !h.isApproved) {
        return sum;
      }
      
      return sum + h.endDate.difference(h.startDate).inDays + 1;
    });
  }

  return sumDays(futureHolidays) + sumDays(pastHolidays);
}