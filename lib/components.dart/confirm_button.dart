import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:east_wolf_calendar_app/app/config/environment.dart';
import 'package:east_wolf_calendar_app/app/routing/routing.dart';
import 'package:east_wolf_calendar_app/bloc/login_cubit/login_cubit.dart';
import 'package:east_wolf_calendar_app/components.dart/custom_button.dart';
import 'package:east_wolf_calendar_app/bloc/data_cubit/data_cubit.dart';
import 'package:east_wolf_calendar_app/domain/models/holidays.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

class ConfirmButton extends StatelessWidget {
  final DateTime? firstSelectedDate;
  final DateTime? secondSelectedDate;
  final TextEditingController reasonController;

  ConfirmButton({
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
        onPressed: () async {
          // 1️⃣ Validation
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

          // 2️⃣ Create local Holiday object
          final newHoliday = Holiday(
            startDate: firstSelectedDate!,
            endDate: secondSelectedDate!,
            reason: reasonController.text.trim(),
          );

          try {
            // 3️⃣ Get current user
            final user = context.read<LoginCubit>().state.userData as User?;

            if (user != null) {
              final databases = Databases(client);
              // 4️⃣ Create document in Appwrite
              final document = await databases.createDocument(
                databaseId: Environment.databaseId,
                collectionId: Environment.collectionId,
                documentId: ID.unique(),
                data: {
                  'userId': user.$id, // Appwrite User ID
                  'startDate': firstSelectedDate!.toIso8601String(),
                  'endDate': secondSelectedDate!.toIso8601String(),
                  'reason': reasonController.text.trim(),
                  'isReviewed': false,
                  'isApproved': false,
                },
              );

              print('Document created: ${document.$id}');
            }
          } catch (e) {
            print('Error adding document: $e');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error adding holiday: $e')),
            );
            return;
          }

          // 5️⃣ Update local Cubit state
          final dataCubit = context.read<DataCubit>();
          dataCubit.updateData([...dataCubit.state, newHoliday]);

          // 6️⃣ Clear input and show confirmation
          reasonController.clear();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Holiday added!')),
          );
        },
      ),
    );
  }
}