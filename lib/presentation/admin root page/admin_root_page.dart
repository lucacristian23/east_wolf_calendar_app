import 'package:east_wolf_calendar_app/presentation/admin/admin_dashboard_page.dart';
import 'package:east_wolf_calendar_app/presentation/office%20presence/office_presence.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/bottom%20nav%20bar/bottomnavbar.dart';
import 'package:flutter/material.dart';
// ⚠️ Update imports based on your structure

class AdminRootPage extends StatefulWidget {
  const AdminRootPage({super.key});

  @override
  State<AdminRootPage> createState() => _AdminRootPageState();
}

class _AdminRootPageState extends State<AdminRootPage> {
  int _currentIndex = 0;

  // 1. Define the Pages
  final List<Widget> _pages = [
    const AdminDashboardPage(),              // Index 0: Dashboard
    const OfficePresencePage(isAdmin: true), // Index 1: Office (Admin View)
    const _AdminCalendarPlaceholder(),       // Index 2: Calendar
  ];

  // 2. Define the Nav Items for Admin
  final List<NavBarItemData> _navItems = [
    const NavBarItemData(icon: Icons.dashboard_rounded, label: 'Dashboard'),
    const NavBarItemData(icon: Icons.business_rounded, label: 'Office'),
    const NavBarItemData(icon: Icons.calendar_month_rounded, label: 'Calendar'),
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ⭐️ extendBody: true allows the content to scroll BEHIND the floating nav bar
      extendBody: true, 
      
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      
      // 3. Use your custom component
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        items: _navItems,
      ),
    );
  }
}

// Temporary Placeholder for Calendar
class _AdminCalendarPlaceholder extends StatelessWidget {
  const _AdminCalendarPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Calendar View")),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.construction, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text("Global Holiday Calendar Coming Soon"),
          ],
        ),
      ),
    );
  }
}