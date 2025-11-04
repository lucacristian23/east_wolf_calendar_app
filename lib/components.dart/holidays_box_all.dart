import 'package:appwrite/appwrite.dart';
import 'package:east_wolf_calendar_app/app/config/environment.dart';
import 'package:east_wolf_calendar_app/app/routing/routing.dart';
import 'package:east_wolf_calendar_app/bloc/data_cubit/data_cubit.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'holiday_card.dart';

class AllHolidaysBox extends StatelessWidget {
  const AllHolidaysBox({super.key});

  /// Determine the color of a holiday card based on its status
  Color _getHolidayCardColor(Holiday holiday) {
    if (!holiday.isReviewed) return Colors.blue.shade100; // Not reviewed
    if (holiday.isApproved) return Colors.green.shade100; // Approved
    return Colors.red.shade100; // Rejected
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DataCubit, List<Holiday>>(
      builder: (context, holidays) {
        if (holidays.isEmpty) {
          return const Center(child: Text("No holidays found."));
        }

        /// Delete function now removes from both Appwrite and DataCubit
        Future<void> deleteHoliday(Holiday holiday) async {
          try {
            final databases = Databases(client);

            // Delete from Appwrite
            await databases.deleteDocument(
              databaseId: Environment.databaseId,
              collectionId: Environment.collectionId,
              documentId: holiday.id,
            );

            // Delete from DataCubit
            context.read<DataCubit>().removeHoliday(holiday);

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Holiday deleted!')),
            );
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to delete holiday: $e')),
            );
          }
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: holidays.map((h) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: HolidayCard(
                  holiday: h,
                  onDelete: deleteHoliday,
                  backgroundColor: _getHolidayCardColor(h),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}