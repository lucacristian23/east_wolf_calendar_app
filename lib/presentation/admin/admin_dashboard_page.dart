import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:east_wolf_calendar_app/app/config/environment.dart';
import 'package:east_wolf_calendar_app/bloc/login_cubit/login_cubit.dart';
import 'package:east_wolf_calendar_app/components.dart/components.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday_record.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AdminDashboardPage extends StatefulWidget {
  final Account account;

  const AdminDashboardPage({super.key, required this.account});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  late Future<List<HolidayRecord>> _holidaysFuture;

  // models.User? loggedInUser; // ⭐️ --- REMOVED ---
  // No longer needed, as we'll use BlocBuilder

  @override
  void initState() {
    super.initState();
    _holidaysFuture = getAllHolidays();
    // ⭐️ --- REMOVED ---
    // The user logic here is no longer needed.
  }

  /// Fetch all holidays from Appwrite
  Future<List<HolidayRecord>> getAllHolidays() async {
    try {
      final databases = Databases(widget.account.client);
      final result = await databases.listDocuments(
        databaseId: Environment.databaseId,
        collectionId: Environment.collectionId,
      );
      return result.documents
          .map((doc) => HolidayRecord.fromMap(doc.data, doc.$id))
          .toList();
    } catch (e) {
      debugPrint('Error fetching all holidays: $e');
      return [];
    }
  }

  /// Show confirmation dialog before logging out
  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out?'),
        // Shape is now handled by your AppTheme!
        // shape: RoundedRectangleBorde....
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white, // Ensure text is white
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

  /// Logout and navigate to login page
  Future<void> _logout(BuildContext context) async {
    try {
      await widget.account.deleteSession(sessionId: 'current');
      context.read<LoginCubit>().logout();
      if (mounted) context.goNamed('login');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ⭐️ --- Get the theme once here ---
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.logout),
          tooltip: 'Logout',
          onPressed: () => _confirmLogout(context),
        ),
        title: const Text(
          "All Holidays (Admin)",
          // Style is now handled by AppTheme!
          // style: TextStyle(
          //   fontSize: 20,
          //   fontWeight: FontWeight.w700,
          // ),
        ),
      ),
      body: Column(
        children: [
          // ⭐️ --- FIX 1: USE A BLOCBUILDER (LIKE PROFILEPAGE) --- ⭐️
          BlocBuilder<LoginCubit, LoginState>(
            builder: (context, state) {
              final user = state.userData as models.User?;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  user?.email ?? 'Admin Email', // Show email
                  // ⭐️ --- FIX 1b: Use the theme from context ---
                  style: theme.textTheme.titleMedium,
                ),
              );
            },
          ),
          // ⭐️ --- FIX 2: WRAP FUTUREBUILDER IN EXPANDED --- ⭐️
          Expanded(
            child: FutureBuilder<List<HolidayRecord>>(
              future: _holidaysFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text('Error loading holidays: ${snapshot.error}'),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('No holidays found.'),
                  );
                }

                final holidays = snapshot.data!;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: AllHolidaysAdminBox(
                    data: holidays.reversed.toList(), // most recent first
                    backgroundColorCard: Colors.orange.shade50,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}