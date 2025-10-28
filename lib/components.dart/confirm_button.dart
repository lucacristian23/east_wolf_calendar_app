import 'package:east_wolf_calendar_app/components.dart/custom_button.dart';
import 'package:east_wolf_calendar_app/cubits/data_cubit.dart';
import 'package:east_wolf_calendar_app/models.dart/holidays.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

class ConfirmButton extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: CustomButton(
        text: 'Confirm',
        onPressed: () {
          if (firstSelectedDate == null || secondSelectedDate == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Please select a start and end date first.'),
              ),
            );
            return;
          }

          if (reasonController.text.trim().isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Please enter a reason.'),
              ),
            );
            return;
          }

          final newHoliday = Holiday(
            startDate: firstSelectedDate!,
            endDate: secondSelectedDate!,
            reason: reasonController.text.trim(),
          );

          final dataCubit = context.read<DataCubit>();
          dataCubit.updateData([...dataCubit.state, newHoliday]);

          // Clear fields via parent references
          reasonController.clear();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Holiday added!')),
          );
        },
      ),
    );
  }
}