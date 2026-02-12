import 'package:east_wolf_calendar_app/presentation/admin/admin_dashboard_page.dart';
import 'package:east_wolf_calendar_app/presentation/profile/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart'; 
import 'package:east_wolf_calendar_app/components.dart/components.dart'; 
import 'package:east_wolf_calendar_app/bloc/bloc.dart'; 

class AdminUserDetailsPage extends StatelessWidget {
  final String userId;
  final Map<String, dynamic> userData;

  const AdminUserDetailsPage({
    super.key,
    required this.userId,
    required this.userData,
  });

  void _showProjectParticipants(BuildContext context, String projectName, List<Map<String, dynamic>> members) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.5,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF1C1C1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[400], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            Text(projectName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: members.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final m = members[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: m['avatarUrl'] != null ? NetworkImage(m['avatarUrl']) : null,
                      child: m['avatarUrl'] == null ? Text(m['name'][0]) : null,
                    ),
                    title: Text(m['name'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.w600)),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _manageProjects(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, 
      backgroundColor: Colors.transparent,
      builder: (context) => ProjectAssignmentSheet(
        userId: userId,
        userData: userData,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final purpleColor = const Color.fromARGB(255, 115, 7, 216);

    String birthdayString = 'Birthday not set';
    if (userData['birthday'] != null) {
      final DateTime date = (userData['birthday'] as Timestamp).toDate();
      birthdayString = DateFormat('d MMMM yyyy').format(date);
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: Center(
          child: SizedBox(
            width: 32,
            height: 32,
            child: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: const Icon(Icons.arrow_back_ios_new, size: 16),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: const Text("User Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              icon: Icon(isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined, size: 20),
              onPressed: () => context.read<ThemeCubit>().toggleTheme(),
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('holidays')
            .where('userId', isEqualTo: userId)
            .snapshots(),
        builder: (context, holidaySnapshot) {
          if (holidaySnapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

          final docs = holidaySnapshot.data?.docs ?? [];
          final allHolidays = docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return Holiday(
              id: doc.id,
              startDate: DateTime.parse(data['startDate']),
              endDate: DateTime.parse(data['endDate']),
              reason: data['reason'],
              isReviewed: data['isReviewed'] ?? false,
              isApproved: data['isApproved'] ?? false,
            );
          }).toList();

          final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
          final futureHolidays = allHolidays.where((h) => h.endDate.isAfter(today) || h.endDate.isAtSameMomentAs(today)).toList();
          final pastHolidays = allHolidays.where((h) => h.endDate.isBefore(today)).toList();

          int daysTook = allHolidays.fold(0, (sum, h) => (h.isReviewed && !h.isApproved) ? sum : sum + h.endDate.difference(h.startDate).inDays + 1);
          int daysLeft = 21 - daysTook;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
            child: Column(
              children: [
                Hero(
                  tag: 'avatar_$userId',
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                    backgroundImage: userData['avatarUrl'] != null ? NetworkImage(userData['avatarUrl']) : null,
                    child: userData['avatarUrl'] == null ? Icon(Icons.person, size: 50, color: theme.colorScheme.primary) : null,
                  ),
                ),
                const SizedBox(height: 16),
                Text("${userData['firstName']} ${userData['lastName']}", style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cake_outlined, size: 14, color: theme.colorScheme.primary),
                    const SizedBox(width: 6),
                    Text(birthdayString, style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.grey[700], fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(userData['email'] ?? "", style: const TextStyle(color: Colors.grey, fontSize: 13)),
                
                const SizedBox(height: 30),
                StatHudBar(daysTook: daysTook, daysLeft: daysLeft),
                const SizedBox(height: 30),

                // --- ⭐️ UPDATED HOLIDAY SECTIONS WITH NEW CARD FLAGS ---
                _buildHolidayList(context, "Future Requests", futureHolidays, isAdmin: true, isPast: false),
                const SizedBox(height: 20),
                if (pastHolidays.isNotEmpty)
                  _buildHolidayList(context, "Past Requests", pastHolidays, isAdmin: true, isPast: true),

                const SizedBox(height: 30),
                _buildProjectsSection(context, isDarkMode),

                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 20),

                // ⭐️ UPDATED PURPLE MANAGE BUTTON
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: () => _manageProjects(context),
                    icon: Icon(Icons.edit_note, size: 20, color: purpleColor),
                    label: Text(
                      "Manage User Projects",
                      style: TextStyle(fontWeight: FontWeight.bold, color: purpleColor),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      backgroundColor: purpleColor.withOpacity(0.1), 
                      side: BorderSide(color: purpleColor.withOpacity(0.3)), 
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Helper to render lists using the updated HolidayCard
  Widget _buildHolidayList(BuildContext context, String title, List<Holiday> holidays, {required bool isAdmin, required bool isPast}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
        ...holidays.map((h) => HolidayCard(
          holiday: h,
          isAdmin: isAdmin,
          isPast: isPast,
          onDelete: (_) {}, // Admin doesn't delete from here, they Reject
        )),
      ],
    );
  }

  Widget _buildProjectsSection(BuildContext context, bool isDarkMode) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('projects')
          .where('memberUids', arrayContains: userId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final projects = snapshot.data!.docs;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 12),
              child: Text("Assigned Projects", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            if (projects.isEmpty)
              const Center(child: Padding(
                padding: EdgeInsets.all(20.0),
                child: Text("Not assigned to any projects", style: TextStyle(color: Colors.grey, fontSize: 13)),
              )),
            ...projects.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final members = List<Map<String, dynamic>>.from(data['members'] ?? []);
              final others = members.where((m) => m['uid'] != userId).toList();

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: isDarkMode ? const Color(0xFF2C2C2E) : Colors.grey[100],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _showProjectParticipants(context, data['name'] ?? 'Project', members),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(data['name'] ?? 'Project', style: const TextStyle(fontWeight: FontWeight.bold)),
                            const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            if (others.isEmpty)
                              const Text("Only member", style: TextStyle(color: Colors.grey, fontSize: 12))
                            else ...[
                              _buildMiniFacepile(others),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  "${others.length} other members",
                                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildMiniFacepile(List<Map<String, dynamic>> others) {
    final display = others.take(3).toList();
    return SizedBox(
      height: 24,
      width: 24.0 + (display.length - 1) * 14.0,
      child: Stack(
        children: [
          for (int i = 0; i < display.length; i++)
            Positioned(
              left: i * 14.0,
              child: CircleAvatar(
                radius: 12,
                backgroundColor: Colors.grey[400],
                backgroundImage: display[i]['avatarUrl'] != null ? NetworkImage(display[i]['avatarUrl']) : null,
                child: display[i]['avatarUrl'] == null ? Text(display[i]['name'][0], style: const TextStyle(fontSize: 10, color: Colors.white)) : null,
              ),
            ),
        ],
      ),
    );
  }
}