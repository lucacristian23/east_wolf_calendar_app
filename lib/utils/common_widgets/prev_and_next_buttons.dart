import 'package:east_wolf_calendar_app/components.dart/custom_button.dart';
import 'package:flutter/material.dart';

class PrevAndNextButtons extends StatelessWidget {
  
 final VoidCallback previousMonth;
 final VoidCallback nextMonth;

  
  const PrevAndNextButtons({
   super.key,
      required this.previousMonth,
        required this.nextMonth,
  });

  @override
  Widget build(BuildContext context) {
   return Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              CustomButton(
                onPressed: previousMonth,
                text: 'Previous Month',
              ),
              CustomButton(
                onPressed: nextMonth,
                text: 'Next Month',
              ),
            ],
          );
  }
}
