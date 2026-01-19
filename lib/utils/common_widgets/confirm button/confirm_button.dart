
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/custom%20button/custom_button.dart';
import 'package:east_wolf_calendar_app/bloc/data_cubit/data_cubit.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

class ConfirmButton extends StatefulWidget {
  final DateTime? firstSelectedDate;
  final DateTime? secondSelectedDate;
  final TextEditingController reasonController;

  const ConfirmButton({
    super.key,
    required this.firstSelectedDate,
    required this.secondSelectedDate,
    required this.reasonController,
  });

  @override
  State<ConfirmButton> createState() => _ConfirmButtonState();
}

class _ConfirmButtonState extends State<ConfirmButton> {
  // ⭐️ UPDATED: Calculates total days excluding Rejected ones
  int getTotalDays(List<Holiday> holidays) {
    return holidays.fold(0, (sum, h) {
      // If Reviewed AND Not Approved -> Rejected. Skip it.
      if (h.isReviewed && !h.isApproved) {
        return sum;
      }
      
      // Otherwise (Approved or Pending), count it.
      return sum + h.endDate.difference(h.startDate).inDays + 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: CustomButton(
        text: 'Confirm',
        onPressed: () async {
          final dataCubit = context.read<DataCubit>();

          // 1. Validate date selection
          if (widget.firstSelectedDate == null ||
              widget.secondSelectedDate == null) {
            showInstantSnackBar(
              context,
              'Please select a start and end date first.'
              , backgroundColor: Colors.yellow
            );
            return;
          }

          // 2. Validate reason
          if (widget.reasonController.text.trim().isEmpty) {
            showInstantSnackBar(context, 'Please enter a reason.', backgroundColor: Colors.yellow);
            return;
          }

          // 3. Check remaining days (using corrected math)
          // We need to check BOTH future and past lists to be accurate with the profile
          final futureHolidays = dataCubit.state;
          final pastHolidays = context.read<PastDataCubit>().state;
          
          final int totalTakenDays = getTotalDays(futureHolidays) + getTotalDays(pastHolidays);

          final int requestedDays =
              widget.secondSelectedDate!
                  .difference(widget.firstSelectedDate!)
                  .inDays +
              1;
              
          final int remainingDays = 21 - totalTakenDays;

          if (requestedDays > remainingDays) {
            showInstantSnackBar(
              context,
              'Cannot request $requestedDays days. You only have $remainingDays days left.', backgroundColor: Colors.yellow
            );
            return;
          }

          // 4. Submit
          final error = await dataCubit.addHoliday(
            startDate: widget.firstSelectedDate!,
            endDate: widget.secondSelectedDate!,
            reason: widget.reasonController.text.trim(),
          );

          if (!context.mounted) return;

          if (error != null) {
            showInstantSnackBar(context, error, backgroundColor: Colors.red);
            return;
          }

          // Success
          widget.reasonController.clear();
          showInstantSnackBar(context, 'Holiday added!', backgroundColor: Colors.green);
        },
      ),
    );
  }
}