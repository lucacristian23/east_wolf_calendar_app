// import 'package:flutter/material.dart';

// class StatHudBar extends StatelessWidget {
//   final int daysTook;
//   final int daysLeft;
//   final int totalDays;

//   const StatHudBar({
//     super.key,
//     required this.daysTook,
//     required this.daysLeft,
//     this.totalDays = 21,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final isDarkMode = theme.brightness == Brightness.dark;
    
//     // Background colors matching your HolidayCard style
//     final cardBackground = isDarkMode ? const Color(0xFF1E1E22) : Colors.white;
//     final textColor = isDarkMode ? Colors.white : Colors.black87;
//     final subTextColor = isDarkMode ? Colors.white54 : Colors.grey;

//     // Calculate percentage for the bar (Days Left / Total)
//     // If daysLeft is 21, percent is 1.0 (Full bar). 
//     final double percent = (daysLeft / totalDays).clamp(0.0, 1.0);

//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//       decoration: BoxDecoration(
//         color: cardBackground,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           // 1. LABELS & NUMBERS
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               // LEFT: TAKEN
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "USED",
//                     style: TextStyle(
//                       fontSize: 11,
//                       fontWeight: FontWeight.w800,
//                       color: subTextColor,
//                       letterSpacing: 1.0,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     "$daysTook",
//                     style: TextStyle(
//                       fontSize: 28,
//                       fontWeight: FontWeight.w900,
//                       color: textColor,
//                       height: 1.0,
//                     ),
//                   ),
//                 ],
//               ),

//               // RIGHT: LEFT
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.end,
//                 children: [
//                   Text(
//                     "REMAINING",
//                     style: TextStyle(
//                       fontSize: 11,
//                       fontWeight: FontWeight.w800,
//                       color: subTextColor,
//                       letterSpacing: 1.0,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     "$daysLeft",
//                     style: TextStyle(
//                       fontSize: 28,
//                       fontWeight: FontWeight.w900,
//                       color: theme.primaryColor, // Purple to indicate 'Health'
//                       height: 1.0,
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
          
//           const SizedBox(height: 16),

//           // 2. THE "HEALTH BAR"
//           Container(
//             height: 12,
//             width: double.infinity,
//             clipBehavior: Clip.hardEdge,
//             decoration: BoxDecoration(
//               // The empty track background
//               color: isDarkMode ? const Color(0xFF2C2C2E) : Colors.grey[200],
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: Stack(
//               children: [
//                 // The Fill
//                 FractionallySizedBox(
//                   widthFactor: percent,
//                   child: Container(
//                     decoration: BoxDecoration(
//                       color: theme.primaryColor, // Purple fill
//                       borderRadius: BorderRadius.circular(6),
//                       boxShadow: [
//                         BoxShadow(
//                           color: theme.primaryColor.withOpacity(0.5),
//                           blurRadius: 6,
//                           offset: const Offset(0, 0),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }