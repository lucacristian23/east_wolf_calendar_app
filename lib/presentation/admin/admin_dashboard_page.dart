import 'package:appwrite/appwrite.dart';
import 'package:east_wolf_calendar_app/app/config/environment.dart';
import 'package:east_wolf_calendar_app/app/routing/routing.dart';
import 'package:east_wolf_calendar_app/bloc/login_cubit/login_cubit.dart';
import 'package:east_wolf_calendar_app/components.dart/admin_all_holidays_box.dart';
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

  @override
  void initState() {
    super.initState();
    _holidaysFuture = getAllHolidays();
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

  /// Logout and navigate to login page
  Future<void> _logout(BuildContext context) async {
    try {
      await widget.account.deleteSession(sessionId: 'current');
      context.read<LoginCubit>().logout(); // Clear cubit state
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
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.logout),
          onPressed: () => _logout(context),
        ),
        title: const Text(
          "All Holidays (Admin)",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: FutureBuilder<List<HolidayRecord>>(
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
              data: holidays,
              backgroundColorCard: Colors.orange.shade50,
            ),
          );
        },
      ),
    );
  }
}
