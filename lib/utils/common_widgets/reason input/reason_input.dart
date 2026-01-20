import 'package:flutter/material.dart';

class ReasonInput extends StatelessWidget {
  final TextEditingController controller;

  const ReasonInput({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Reason for days off',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            // ⭐️ 1. Make it taller (textarea style)
            maxLines: 4, 
            
            // ⭐️ 2. Optional: Add character limit to match your screenshot
            maxLength: 200, 

            decoration: InputDecoration(
              hintText: 'Enter reason...',
              filled: true,
              fillColor: Colors.grey[200],
              
              // ⭐️ 3. This helps the hint text align at the top-left for multiline
              alignLabelWithHint: true, 

              contentPadding: const EdgeInsets.all(16),
              
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: primaryColor,
                  width: 2.0,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}