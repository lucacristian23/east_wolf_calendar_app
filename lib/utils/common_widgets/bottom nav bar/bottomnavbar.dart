import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
  });

  void _onItemTapped(BuildContext context, int index) {
    if (index == currentIndex) return;

    switch (index) {
      case 0:
        context.goNamed('calendar'); // Make sure route name matches routes.dart
        break;
      case 1:
        context.goNamed('officePresence');
        break;
      case 2:
        context.goNamed('profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    // Custom container to match your "Floating HUD" aesthetic
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      height: 70,
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E), // Dark pill color (matching your previous HUD)
        borderRadius: BorderRadius.circular(35),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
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
            onTap: () => _onItemTapped(context, 0),
          ),
          _NavBarItem(
            icon: Icons.business_rounded, // Office icon
            label: "Office",
            isSelected: currentIndex == 1,
            onTap: () => _onItemTapped(context, 1),
          ),
          _NavBarItem(
            icon: Icons.person_rounded,
            label: "Profile",
            isSelected: currentIndex == 2,
            onTap: () => _onItemTapped(context, 2),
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
    // Active color (e.g., your primary purple or white) vs Inactive (grey)
    final color = isSelected ? Colors.white : Colors.grey;
    final theme = Theme.of(context);
    
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isSelected ? theme.colorScheme.primary : Colors.grey, // Highlight color
            size: 26,
          ),
          const SizedBox(height: 4),
          if (isSelected) // Optional: Show label only when selected for cleaner look
            Container(
              width: 4,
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