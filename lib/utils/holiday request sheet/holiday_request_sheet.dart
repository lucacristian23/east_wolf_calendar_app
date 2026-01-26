import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/bloc/data_cubit/data_cubit.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';



class HolidayRequestSheet extends StatefulWidget {
  final DateTime firstDate;
  final DateTime secondDate;
  final VoidCallback onSuccess;

  const HolidayRequestSheet({
    super.key,
    required this.firstDate,
    required this.secondDate,
    required this.onSuccess,
  });

  @override
  State<HolidayRequestSheet> createState() => _HolidayRequestSheetState();
}

class _HolidayRequestSheetState extends State<HolidayRequestSheet> {
  final TextEditingController _reasonController = TextEditingController();

  int _getTotalDays(List<Holiday> holidays) {
    return holidays.fold(0, (sum, h) {
      if (h.isReviewed && !h.isApproved) return sum;
      return sum + h.endDate.difference(h.startDate).inDays + 1;
    });
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.only(
        left: 16, 
        right: 16, 
        top: 16, 
        bottom: bottomPadding + 24
      ),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1C1C1E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.grey[700] : Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          Text(
            'Request Time Off',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            '${widget.firstDate.day}/${widget.firstDate.month} - ${widget.secondDate.day}/${widget.secondDate.month}',
            style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          
          const Text(
            'Reason',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _reasonController,
            maxLines: 4,
            maxLength: 200,
            style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
            decoration: InputDecoration(
              hintText: 'Enter reason...',
              hintStyle: TextStyle(color: Colors.grey[500]),
              filled: true,
              fillColor: isDarkMode ? Colors.grey[800] : Colors.grey[200],
              alignLabelWithHint: true,
              contentPadding: const EdgeInsets.all(16),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: theme.primaryColor, width: 2.0),
              ),
            ),
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                // 1. Validate Reason
                if (_reasonController.text.trim().isEmpty) {
                  // ⭐️ FIX: Close modal first, then show error
                  Navigator.pop(context); 
                  showInstantSnackBar(
                    context, 
                    'Please enter a reason.', 
                    backgroundColor: Colors.orange
                  );
                  return;
                }

                final dataCubit = context.read<DataCubit>();
                final futureHolidays = dataCubit.state;
                final pastHolidays = context.read<PastDataCubit>().state;

                final int totalTakenDays = _getTotalDays(futureHolidays) + _getTotalDays(pastHolidays);
                final int requestedDays = widget.secondDate.difference(widget.firstDate).inDays + 1;
                final int remainingDays = 21 - totalTakenDays;

                // 2. Validate Days Limit
                if (requestedDays > remainingDays) {
                  // ⭐️ FIX: Close modal first, then show error
                  Navigator.pop(context); 
                  showInstantSnackBar(
                    context, 
                    "Cannot request $requestedDays days. Only $remainingDays left.", 
                    backgroundColor: Colors.red
                  );
                  return;
                }

                // 3. Submit
                final error = await dataCubit.addHoliday(
                  startDate: widget.firstDate,
                  endDate: widget.secondDate,
                  reason: _reasonController.text.trim(),
                );

                if (!context.mounted) return;
                
                // ⭐️ FIX: Close modal regardless of outcome now
                Navigator.pop(context); 

                if (error != null) {
                   showInstantSnackBar(context, error, backgroundColor: Colors.red);
                } else {
                  widget.onSuccess(); 
                  showInstantSnackBar(context, "Holiday added!", backgroundColor: Colors.green);
                }
              },
              child: const Text(
                'Confirm Request',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}