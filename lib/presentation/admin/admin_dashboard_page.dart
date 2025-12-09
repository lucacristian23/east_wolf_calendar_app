import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/components.dart/admin_filter_chip.dart';
import 'package:east_wolf_calendar_app/components.dart/components.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday_record.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  // Original full list
  List<HolidayRecord> _allHolidays = [];
  // Filtered list to display
  List<HolidayRecord> _filteredHolidays = [];

  bool _isLoading = true;
  String? _errorMessage;

  // Filter State
  String _selectedFilter = 'All'; // All, Pending, Approved, Rejected
  String _selectedSort = 'Latest'; // Latest, Earliest
  String? _selectedUserId; // null means "All Users"

  @override
  void initState() {
    super.initState();
    _fetchHolidays();
  }

  Future<void> _fetchHolidays() async {
    setState(() => _isLoading = true);
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('holidays')
          .get();

      final holidays = querySnapshot.docs
          .map((doc) => HolidayRecord.fromMap(doc.data(), doc.id))
          .toList();

      if (mounted) {
        setState(() {
          _allHolidays = holidays;
          _applyFilters(); // Initial filter application
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  // Filter Logic
  void _applyFilters() {
    List<HolidayRecord> temp = List.from(_allHolidays);

    // 1. Filter by User
    if (_selectedUserId != null) {
      temp = temp.where((h) => h.userId == _selectedUserId).toList();
    }

    // 2. Filter by Status
    switch (_selectedFilter) {
      case 'Pending':
        temp = temp.where((h) => !h.isReviewed).toList();
        break;
      case 'Approved':
        temp = temp.where((h) => h.isApproved).toList();
        break;
      case 'Rejected':
        temp = temp.where((h) => h.isReviewed && !h.isApproved).toList();
        break;
      case 'All':
      default:
        break;
    }

    // 3. Sort by Date
    if (_selectedSort == 'Latest') {
      temp.sort((a, b) => b.startDate.compareTo(a.startDate));
    } else {
      temp.sort((a, b) => a.startDate.compareTo(b.startDate));
    }

    setState(() {
      _filteredHolidays = temp;
    });
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes, log out'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await _logout(context);
    }
  }

  Future<void> _logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      if (mounted) context.read<LoginCubit>().logout();
      if (mounted) context.goNamed('login');
      if (mounted) showInstantSnackBar(context, 'Logged out successfully.');
    } catch (e) {
      if (mounted) {
        showInstantSnackBar(context, 'Logout failed: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.logout, size: 24),
          tooltip: 'Logout',
          onPressed: () => _confirmLogout(context),
        ),
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: isDarkMode
                  ? const Icon(
                      Icons.light_mode_outlined,
                      key: ValueKey('moonIcon'),
                      size: 24,
                    )
                  : const Icon(
                      Icons.dark_mode_outlined,
                      key: ValueKey('sun'),
                      size: 24,
                    ),
            ),
            onPressed: () {
              context.read<ThemeCubit>().toggleTheme();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Admin Email Header
          BlocBuilder<LoginCubit, LoginState>(
            builder: (context, state) {
              final user = state.user;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  user?.email ?? 'Admin Email',
                  style: theme.textTheme.titleMedium,
                ),
              );
            },
          ),

          // ⭐️ 2. User Filter Dropdown (StreamBuilder)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox(
                    height: 50,
                    child: Center(child: LinearProgressIndicator()),
                  );
                }

                // Extract users list for dropdown
                final users = snapshot.data!.docs;

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String?>(
                      isExpanded: true,
                      hint: const Text("Filter by User"),
                      value: _selectedUserId,
                      dropdownColor: isDarkMode
                          ? Colors.grey[800]
                          : Colors.white,
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text("All Users"),
                        ),
                        ...users.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          final firstName = data['firstName'] ?? 'Unknown';
                          final lastName = data['lastName'] ?? '';
                          // Optional: use firstName/lastName if available
                          return DropdownMenuItem<String>(
                            value: doc.id, // User UID
                            child: Text(
                              firstName + " " + lastName,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }),
                      ],
                      onChanged: (val) {
                        setState(() {
                          _selectedUserId = val;
                          _applyFilters();
                        });
                      },
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // 3. Filter & Sort Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                AdminFilterChip(
                  label: 'All',
                  selectedItem: _selectedFilter,
                  onSelected: (val) {
                    setState(() {
                      _selectedFilter = val;
                      _applyFilters();
                    });
                  },
                  lightModeColor: theme.colorScheme.primary,
                  darkModeColor: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                AdminFilterChip(
                  label: 'Pending',
                  selectedItem: _selectedFilter,
                  onSelected: (val) {
                    setState(() {
                      _selectedFilter = val;
                      _applyFilters();
                    });
                  },
                  lightModeColor: theme.colorScheme.primary,
                  darkModeColor: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                AdminFilterChip(
                  label: 'Approved',
                  selectedItem: _selectedFilter,
                  onSelected: (val) {
                    setState(() {
                      _selectedFilter = val;
                      _applyFilters();
                    });
                  },
                  lightModeColor: theme.colorScheme.primary,
                  darkModeColor: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                AdminFilterChip(
                  label: 'Rejected',
                  selectedItem: _selectedFilter,
                  onSelected: (val) {
                    setState(() {
                      _selectedFilter = val;
                      _applyFilters();
                    });
                  },
                  lightModeColor: theme.colorScheme.primary,
                  darkModeColor: theme.colorScheme.primary,
                ),
                const SizedBox(width: 16),
                // Divider-ish
                Container(width: 1, height: 24, color: Colors.grey),
                const SizedBox(width: 16),
                AdminFilterChip(
                  label: 'Latest',
                  selectedItem: _selectedSort,
                  onSelected: (val) {
                    setState(() {
                      _selectedSort = val;
                      _applyFilters();
                    });
                  },
                  lightModeColor: theme.colorScheme.secondary,
                  darkModeColor: theme.colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                AdminFilterChip(
                  label: 'Earliest',
                  selectedItem: _selectedSort,
                  onSelected: (val) {
                    setState(() {
                      _selectedSort = val;
                      _applyFilters();
                    });
                  },
                  lightModeColor: theme.colorScheme.secondary,
                  darkModeColor: theme.colorScheme.secondary,
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // 4. Holiday List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                ? Center(child: Text("Error: $_errorMessage"))
                : _filteredHolidays.isEmpty
                ? Center(
                    child: Text(
                      'No holidays found.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: AllHolidaysAdminBox(
                      data: _filteredHolidays,
                      backgroundColorCard: isDarkMode
                          ? const Color(0xFF2C2C2E)
                          : Colors.orange.shade50,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
