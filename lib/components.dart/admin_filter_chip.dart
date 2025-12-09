import 'package:flutter/material.dart';

class AdminFilterChip extends StatelessWidget {
  final String label;
  final String selectedItem;
  final Function(String) onSelected;
  final Color lightModeColor;
  final Color darkModeColor;

  const AdminFilterChip({
    super.key,
    required this.label,
    required this.selectedItem,
    required this.onSelected,
    required this.lightModeColor,
    required this.darkModeColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final isSelected = selectedItem == label;

    // Determine the active color based on current theme mode
    final activeColor = isDarkMode ? darkModeColor : lightModeColor;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (bool selected) {
        if (selected) {
          onSelected(label);
        }
      },
      // Use the passed color when selected
      selectedColor: activeColor,
      labelStyle: TextStyle(
        // White text on selected 
        // Standard black/white on unselected backgrounds
        color: isSelected 
            ? Colors.white 
            : (isDarkMode ? Colors.white : Colors.black),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      backgroundColor: isDarkMode ? const Color.fromARGB(255, 154, 45, 45) : Colors.grey[200],
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}