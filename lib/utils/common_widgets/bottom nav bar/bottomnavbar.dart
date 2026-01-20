import 'package:flutter/material.dart';

import 'package:flutter/material.dart';

import 'package:flutter/material.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Check Theme Brightness
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // 2. Smart Colors Configuration
    final backgroundColor = isDarkMode 
        ? const Color(0xFF2C2C2E) // Lighter grey (Standard iOS Dark Surface) to pop against black
        : Colors.white;           // Keep white, but we'll add a border
    
    final borderColor = isDarkMode
        ? Colors.white.withOpacity(0.12) // Subtle white outline for dark mode
        : Colors.grey.shade300;          // Crisp grey outline for light mode

    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      height: 70,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(35),
        
        // 3. Border: The key to "Smart" contrast
        border: Border.all(
          color: borderColor,
          width: 1.0,
        ),
        
        // 4. Refined Shadow
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.1),
            blurRadius: 20,
            spreadRadius: 0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _NavBarItem(
            icon: Icons.calendar_today_rounded,
            label: "Calendar",
            isSelected: currentIndex == 0,
            onTap: () => onTap(0),
          ),
          _NavBarItem(
            icon: Icons.business_rounded,
            label: "Office",
            isSelected: currentIndex == 1,
            onTap: () => onTap(1),
          ),
          _NavBarItem(
            icon: Icons.person_rounded,
            label: "Profile",
            isSelected: currentIndex == 2,
            onTap: () => onTap(2),
          ),
        ],
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    // Smart Icon Colors
    // If selected: Use Primary Color
    // If inactive: Use a color that is visible on the specific background
    final inactiveColor = isDarkMode 
        ? Colors.grey.shade500 
        : Colors.grey.shade400;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isSelected ? theme.colorScheme.primary : inactiveColor,
            size: 26,
          ),
          const SizedBox(height: 4),
          
          // Indicator Dot
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isSelected ? 4 : 0,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              shape: BoxShape.circle,
            ),
          )
        ],
      ),
    );
  }
}