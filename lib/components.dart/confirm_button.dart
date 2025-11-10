import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:east_wolf_calendar_app/app/config/environment.dart';
import 'package:east_wolf_calendar_app/app/routing/routing.dart';
import 'package:east_wolf_calendar_app/bloc/login_cubit/login_cubit.dart';
import 'package:east_wolf_calendar_app/components.dart/custom_button.dart';
import 'package:east_wolf_calendar_app/bloc/data_cubit/data_cubit.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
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
  int getTotalDays(List<Holiday> holidays) {
    return holidays.fold(
      0,
      (sum, h) => sum + h.endDate.difference(h.startDate).inDays + 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: CustomButton(
        text: 'Confirm',
        onPressed: () async {
          // ✅ Capture cubits *before* any async gap
          final loginCubit = context.read<LoginCubit>();
          final dataCubit = context.read<DataCubit>();

          // 1️⃣ Validate date selection
          if (widget.firstSelectedDate == null ||
              widget.secondSelectedDate == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Please select a start and end date first.')),
            );
            return;
          }

          // 2️⃣ Validate reason
          if (widget.reasonController.text.trim().isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Please enter a reason.')),
            );
            return;
          }

          // 3️⃣ Check remaining days
          final totalTakenDays = getTotalDays(dataCubit.state);
          final requestedDays = widget.secondSelectedDate!
                  .difference(widget.firstSelectedDate!)
                  .inDays +
              1;
          final remainingDays = 21 - totalTakenDays;

          if (requestedDays > remainingDays) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    'Cannot request $requestedDays days. You only have $remainingDays days left.'),
              ),
            );
            return;
          }

          try {
            // 4️⃣ Send to Appwrite
            final user = loginCubit.state.userData as User?;
            if (user == null) return;

            final databases = Databases(client);
            final document = await databases.createDocument(
              databaseId: Environment.databaseId,
              collectionId: Environment.collectionId,
              documentId: ID.unique(),
              data: {
                'userId': user.$id,
                'email': user.name,
                'startDate': widget.firstSelectedDate!.toIso8601String(),
                'endDate': widget.secondSelectedDate!.toIso8601String(),
                'reason': widget.reasonController.text.trim(),
                'isReviewed': false,
                'isApproved': false,
              },
            );

            if (!mounted) return;

            // 5️⃣ Update local cubit
            final newHoliday = Holiday(
              id: document.$id,
              startDate: widget.firstSelectedDate!,
              endDate: widget.secondSelectedDate!,
              reason: widget.reasonController.text.trim(),
            );

            dataCubit.updateData([...dataCubit.state, newHoliday]);
            widget.reasonController.clear();

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Holiday added!')),
            );
          } catch (e) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error adding holiday: $e')),
            );
          }
        },
      ),
    );
  }
}