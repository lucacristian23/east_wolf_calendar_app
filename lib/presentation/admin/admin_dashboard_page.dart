import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/bloc/login_cubit/login_cubit.dart';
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
  late Future<List<HolidayRecord>> _holidaysFuture;

  @override
  void initState() {
    super.initState();
    _holidaysFuture = getAllHolidays();
  }

  /// Fetch all holidays from Appwrite
  Future<List<HolidayRecord>> getAllHolidays() async {
    try {
      // Get the Firestore instance
      final querySnapshot = await FirebaseFirestore.instance
          .collection('holidays')
          .get();

      // Map each document to HolidayRecord
      return querySnapshot.docs
          .map((doc) => HolidayRecord.fromMap(doc.data(), doc.id))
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

  /// Logout and navigate to login page
  Future<void> _logout(BuildContext context) async {
    try {
      //  Sign out the user from Firebase
      await FirebaseAuth.instance.signOut();

      //  Reset the login cubit state
      context.read<LoginCubit>().logout();

      //  Navigate to login page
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

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.logout),
          tooltip: 'Logout',
          onPressed: () => _confirmLogout(context),
        ),
        title: const Text("All Holidays (Admin)"),
      ),
      body: Column(
        children: [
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
                  return const Center(child: Text('No holidays found.'));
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
