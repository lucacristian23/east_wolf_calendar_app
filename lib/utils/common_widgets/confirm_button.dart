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
              print("Confirm button pressed!"); 
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Please enter a reason.'),
              ),
            );
            return;
          }

          // 1.5️⃣ Check if holiday exceeds remaining days
          final dataCubit = context.read<DataCubit>();
          final totalTakenDays = getTotalDays(dataCubit.state);

          final requestedDays =
              secondSelectedDate!.difference(firstSelectedDate!).inDays + 1;

          final remainingDays = 21 - totalTakenDays;
print('totalTakenDays');
print(totalTakenDays);
print('requestedDays');
print(requestedDays);
print('remainingDays');
print(remainingDays);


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
            // 2️⃣ Send data to Appwrite
            final user = context.read<LoginCubit>().state.userData as User?;
            if (user == null) return;

            final databases = Databases(client);
            final document = await databases.createDocument(
              databaseId: Environment.databaseId,
              collectionId: Environment.collectionId,
              documentId: ID.unique(),
              data: {
                'userId': user.$id,
                'email': user.name,
                'startDate': firstSelectedDate!.toIso8601String(),
                'endDate': secondSelectedDate!.toIso8601String(),
                'reason': reasonController.text.trim(),
                'isReviewed': false,
                'isApproved': false,
              },
            );

            // 3️⃣ Create local Holiday object with Appwrite ID
            final newHoliday = Holiday(
              id: document.$id,
              startDate: firstSelectedDate!,
              endDate: secondSelectedDate!,
              reason: reasonController.text.trim(),
            );

            // Update local Cubit state
            dataCubit.updateData([...dataCubit.state, newHoliday]);

            // Clear input and show confirmation
            reasonController.clear();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Holiday added!')),
            );
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error adding holiday: $e')),
            );
            print('Error adding document: $e');
          }
        },
      ),
    );
  }
}
