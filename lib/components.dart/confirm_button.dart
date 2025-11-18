
import 'package:east_wolf_calendar_app/bloc/login_cubit/login_cubit.dart';
import 'package:east_wolf_calendar_app/components.dart/custom_button.dart';
import 'package:east_wolf_calendar_app/bloc/data_cubit/data_cubit.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils.dart/snackbar_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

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
          print('INAINTE');
          final dataCubit = context.read<DataCubit>();
          print(dataCubit);
          print('DUPA');
          // 1️⃣ Validate date selection
          if (widget.firstSelectedDate == null ||
              widget.secondSelectedDate == null) {
            showInstantSnackBar(
              context,
              'Please select a start and end date first.',
            );
            return;
          }

          // 2️⃣ Validate reason
          if (widget.reasonController.text.trim().isEmpty) {
            showInstantSnackBar(context, 'Please enter a reason.');
            return;
          }

          // 3️⃣ Check remaining days
          final totalTakenDays = getTotalDays(dataCubit.state);
          final requestedDays =
              widget.secondSelectedDate!
                  .difference(widget.firstSelectedDate!)
                  .inDays +
              1;
          final remainingDays = 21 - totalTakenDays;

          if (requestedDays > remainingDays) {
            showInstantSnackBar(
              context,
              'Cannot request $requestedDays days. You only have $remainingDays days left.',
            );
            return;
          }
          print('INAINTE NEW HOLIDAY1111');
          // try {
          //   // 4️⃣ Send to Appwrite
          //   final user = loginCubit.state.userData as Object;
          //   print('INAINTE NEW HOLIDAy7777');
          //   print(user);
          //   if (user == null) return;

          //   final documentRef = await FirebaseFirestore.instance
          //       .collection('holidays') // Your collection name
          //       .add({
          //         'userId': 'dqdqd',
          //         'email': user.email,
          //         'startDate': widget.firstSelectedDate!.toIso8601String(),
          //         'endDate': widget.secondSelectedDate!.toIso8601String(),
          //         'reason': widget.reasonController.text.trim(),
          //         'isReviewed': false,
          //         'isApproved': false,
          //       });
          //   print('INAINTE NEW HOLIDAY222');
          //   if (!mounted) return;
          //   print('INAINTE NEW HOLIDAY333');
          //   // 5️⃣ Update local cubit
          //   final newHoliday = Holiday(
          //     id: 'rr',
          //     startDate: widget.firstSelectedDate!,
          //     endDate: widget.secondSelectedDate!,
          //     reason: widget.reasonController.text.trim(),
          //   );

          //   dataCubit.updateData([...dataCubit.state, newHoliday]);
          //   widget.reasonController.clear();
          //   showInstantSnackBar(context, 'Holiday added!');
          // } catch (e) {
          //   if (!mounted) return;
          //   showInstantSnackBar(context, 'Error adding holiday: $e');
          // }

try {
  print('➡ Adding new holiday...');

  // Get current Firebase user
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    showInstantSnackBar(context, 'No logged-in user.');
    return;
  }

  // Save holiday to Firestore
  final docRef = await FirebaseFirestore.instance
      .collection('holidays')
      .add({
        'userId': user.uid,
        'email': user.email ?? '',
        'startDate': widget.firstSelectedDate!.toIso8601String(),
        'endDate': widget.secondSelectedDate!.toIso8601String(),
        'reason': widget.reasonController.text.trim(),
        'isReviewed': false,
        'isApproved': false,
      });

  print('✔ Holiday saved with Firestore ID: ${docRef.id}');

  if (!mounted) return;

  // Add holiday locally
  final newHoliday = Holiday(
    id: docRef.id,
    startDate: widget.firstSelectedDate!,
    endDate: widget.secondSelectedDate!,
    reason: widget.reasonController.text.trim(),
  );

  dataCubit.updateData([...dataCubit.state, newHoliday]);

  widget.reasonController.clear();
  showInstantSnackBar(context, 'Holiday added!');
} catch (e) {
  if (!mounted) return;
  showInstantSnackBar(context, 'Error adding holiday: $e');
}




        },
      ),
    );
  }
}
