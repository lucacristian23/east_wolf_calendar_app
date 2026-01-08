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
import 'package:intl/intl.dart';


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
  
  // Toggle the project section visibility
  bool _showProjectsSection = false;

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

  // ⭐️ Logic: Approve Holiday
  Future<void> _approveHoliday(HolidayRecord holiday) async {
    try {
      await FirebaseFirestore.instance
          .collection('holidays')
          .doc(holiday.id)
          .update({'isReviewed': true, 'isApproved': true});

      if (mounted) {
        setState(() {
          final index = _allHolidays.indexWhere((h) => h.id == holiday.id);
          if (index != -1) {
            final old = _allHolidays[index];
            _allHolidays[index] = HolidayRecord(
              id: old.id,
              userId: old.userId,
              email: old.email,
              firstName: old.firstName,
              lastName: old.lastName,
              startDate: old.startDate,
              endDate: old.endDate,
              reason: old.reason,
              isReviewed: true,
              isApproved: true,
            );
            _applyFilters();
          }
        });
        showInstantSnackBar(context, '✅ Holiday approved!');
      }
    } catch (e) {
      if (mounted) showInstantSnackBar(context, '❌ Error: $e');
    }
  }

  // ⭐️ Logic: Reject Holiday
  Future<void> _rejectHoliday(HolidayRecord holiday) async {
    try {
      await FirebaseFirestore.instance
          .collection('holidays')
          .doc(holiday.id)
          .update({'isReviewed': true, 'isApproved': false});

      if (mounted) {
        setState(() {
          final index = _allHolidays.indexWhere((h) => h.id == holiday.id);
          if (index != -1) {
            final old = _allHolidays[index];
            _allHolidays[index] = HolidayRecord(
              id: old.id,
              userId: old.userId,
              email: old.email,
              firstName: old.firstName,
              lastName: old.lastName,
              startDate: old.startDate,
              endDate: old.endDate,
              reason: old.reason,
              isReviewed: true,
              isApproved: false,
            );
            _applyFilters();
          }
        });
        showInstantSnackBar(context, '🚫 Holiday rejected!');
      }
    } catch (e) {
      if (mounted) showInstantSnackBar(context, '❌ Error: $e');
    }
  }

  // ⭐️ Logic: Show Dialog -> Choose Existing OR Create New Project
  Future<void> _showAddProjectDialog(
    BuildContext context, {
    required String userId,
    required String firstName,
    required String lastName,
    required String? avatarUrl,
  }) async {
    final TextEditingController nameController = TextEditingController();
    String? selectedExistingProjectId;
    bool isSubmitting = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add User to Project'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Assign this user to an existing project or create a new one.',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),

                    // 1. Existing Projects Dropdown
                    const Text(
                      'Select Existing Project',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('projects')
                          .orderBy('name')
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const LinearProgressIndicator();
                        }
                        final projects = snapshot.data!.docs;

                        if (projects.isEmpty) {
                          return const Text(
                            "No projects found. Create one below.",
                            style: TextStyle(fontStyle: FontStyle.italic),
                          );
                        }

                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              hint: const Text("Choose a project..."),
                              value: selectedExistingProjectId,
                              items: projects.map((doc) {
                                final data = doc.data() as Map<String, dynamic>;
                                return DropdownMenuItem<String>(
                                  value: doc.id,
                                  child: Text(data['name'] ?? 'Unnamed'),
                                );
                              }).toList(),
                              onChanged: (val) {
                                setDialogState(() {
                                  selectedExistingProjectId = val;
                                  if (val != null) nameController.clear();
                                });
                              },
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 16),
                    Row(
                      children: const [
                        Expanded(child: Divider()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Text("OR"),
                        ),
                        Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 2. New Project Input
                    const Text(
                      'Create New Project',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        hintText: 'e.g. Website Redesign',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (val) {
                        if (val.isNotEmpty &&
                            selectedExistingProjectId != null) {
                          setDialogState(() {
                            selectedExistingProjectId = null;
                          });
                        }
                      },
                    ),

                    if (isSubmitting) ...[
                      const SizedBox(height: 20),
                      const LinearProgressIndicator(),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          final newProjectName = nameController.text.trim();
                          if (newProjectName.isEmpty &&
                              selectedExistingProjectId == null) {
                            return;
                          }

                          setDialogState(() => isSubmitting = true);

                          try {
                            final memberData = {
                              'uid': userId,
                              'name': '$firstName $lastName'.trim(),
                              'avatarUrl': avatarUrl,
                            };

                            if (selectedExistingProjectId != null) {
                              // Use arrayUnion to avoid duplicates
                              await FirebaseFirestore.instance
                                  .collection('projects')
                                  .doc(selectedExistingProjectId)
                                  .update({
                                'memberUids': FieldValue.arrayUnion([userId]),
                                'members': FieldValue.arrayUnion([memberData]),
                              });
                              if (context.mounted) {
                                showInstantSnackBar(context,
                                    '✅ User added to existing project!');
                              }
                            } else {
                              await FirebaseFirestore.instance
                                  .collection('projects')
                                  .add({
                                'name': newProjectName,
                                'createdAt': FieldValue.serverTimestamp(),
                                'memberUids': [userId],
                                'members': [memberData],
                              });
                              if (context.mounted) {
                                showInstantSnackBar(context,
                                    '✅ Project "$newProjectName" created!');
                              }
                            }

                            if (context.mounted) Navigator.pop(ctx);
                          } catch (e) {
                            setDialogState(() => isSubmitting = false);
                            if (context.mounted) {
                              showInstantSnackBar(context, '❌ Error: $e');
                            }
                          }
                        },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ⭐️ Logic: Show Participants Bottom Sheet
  void _showProjectParticipantsSheet(
    BuildContext context,
    String projectId,
    String projectName,
    List<dynamic> members,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final theme = Theme.of(context);
        final isDarkMode = theme.brightness == Brightness.dark;
        return Container(
          height: MediaQuery.of(context).size.height * 0.6,
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xFF2C2C2E) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Icon(Icons.group, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        projectName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      iconSize: 20,
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: members.length,
                  itemBuilder: (context, index) {
                    final member = members[index] as Map<String, dynamic>;
                    final mName = member['name'] ?? 'Unknown';
                    final mAvatar = member['avatarUrl'];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 0,
                      color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundImage: mAvatar != null
                              ? NetworkImage(mAvatar)
                              : null,
                          child: mAvatar == null
                              ? Text(mName.isNotEmpty ? mName[0] : '?')
                              : null,
                        ),
                        // 🟢 Removed UID Subtitle
                        title: Text(mName,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        trailing: IconButton(
                          iconSize: 20,
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          tooltip: "Remove from project",
                          onPressed: () {
                            _confirmRemoveMember(
                                context, projectId, projectName, member);
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ⭐️ Logic: Remove Member from Project
  Future<void> _confirmRemoveMember(
    BuildContext context,
    String projectId,
    String projectName,
    Map<String, dynamic> memberMap,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Remove Member"),
        content: Text(
            "Are you sure you want to remove ${memberMap['name']} from $projectName?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Remove", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await FirebaseFirestore.instance
            .collection('projects')
            .doc(projectId)
            .update({
          'memberUids': FieldValue.arrayRemove([memberMap['uid']]),
          'members': FieldValue.arrayRemove([memberMap]),
        });

        if (mounted) {
          Navigator.of(context).pop();
          showInstantSnackBar(context, "Removed ${memberMap['name']} from project.");
        }
      } catch (e) {
        if (mounted) showInstantSnackBar(context, "Error: $e");
      }
    }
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

  // ⭐️ Helper: Build the fancy project card with preview avatars
  Widget _buildProjectCard(
      BuildContext context, DocumentSnapshot projectDoc, bool isDarkMode) {
    final data = projectDoc.data() as Map<String, dynamic>;
    final projectId = projectDoc.id;
    final projectName = data['name'] ?? 'Unnamed Project';
    final List<dynamic> members = data['members'] ?? [];

    final otherMembers = members.where((m) {
      return m['uid'] != _selectedUserId;
    }).toList();

    final previewMembers = otherMembers.take(3).toList();
    final remainingCount = otherMembers.length - previewMembers.length;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.black26 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDarkMode ? Colors.white10 : Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Project Name
          Text(
            projectName,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),

          // Avatars Row + Action
          Row(
            children: [
              if (previewMembers.isNotEmpty)
                SizedBox(
                  height: 32,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: previewMembers.length,
                    itemBuilder: (context, index) {
                      final m = previewMembers[index];
                      final url = m['avatarUrl'];
                      return Align(
                        widthFactor: 0.8,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDarkMode ? const Color(0xFF2C2C2E) : Colors.white,
                              width: 2,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 14,
                            backgroundColor: Colors.grey.shade300,
                            child: url != null
                                ? ClipOval(
                                    child: Image.network(
                                      url,
                                      width: 28,
                                      height: 28,
                                      fit: BoxFit.cover,
                                      loadingBuilder:
                                          (context, child, loadingProgress) {
                                        if (loadingProgress == null) return child;
                                        return const Padding(
                                          padding: EdgeInsets.all(8.0),
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        );
                                      },
                                      errorBuilder: (context, error, stackTrace) =>
                                          const Icon(Icons.person, size: 16),
                                    ),
                                  )
                                : Text(
                                    (m['name'] as String).isNotEmpty
                                        ? (m['name'] as String)[0]
                                        : '?',
                                    style: const TextStyle(fontSize: 10),
                                  ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              
              if (previewMembers.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(
                  remainingCount > 0
                      ? "+ $remainingCount others"
                      : "are also here",
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ] else 
                Text(
                  "Only member",
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),

              const Spacer(),

              // "View Participants" Button
              InkWell(
                onTap: () => _showProjectParticipantsSheet(
                  context,
                  projectId,
                  projectName,
                  members,
                ),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: const [
                      Text(
                        "See all",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      Icon(Icons.keyboard_arrow_right,
                          size: 16, color: Colors.blue),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ⭐️ RESTORED & UPDATED: User Stats HUD with AnimatedCrossFade
  Widget _buildUserStatsHeader(BuildContext context) {
    if (_selectedUserId == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final cardColor = isDarkMode ? const Color(0xFF2C2C2E) : Colors.white;
    final textColor = isDarkMode ? Colors.white : Colors.black87;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(_selectedUserId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const SizedBox.shrink();
        }

        final data = snapshot.data!.data() as Map<String, dynamic>;
        final firstName = data['firstName'] ?? '';
        final lastName = data['lastName'] ?? '';
        final avatarUrl = data['avatarUrl'];
        final birthdayTs = data['birthday'] as Timestamp?;

        final userHolidays = _allHolidays
            .where((h) => h.userId == _selectedUserId && h.isApproved)
            .toList();
        final daysTaken = userHolidays.fold(
          0,
          (sum, h) => sum + h.endDate.difference(h.startDate).inDays + 1,
        );

        const totalDays = 21;
        final daysLeft = totalDays - daysTaken;

        String birthdayString = 'Not set';
        if (birthdayTs != null) {
          birthdayString = DateFormat('d MMM yyyy').format(birthdayTs.toDate());
        }

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. User Info Row
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                    backgroundImage: avatarUrl != null
                        ? NetworkImage(avatarUrl)
                        : null,
                    child: avatarUrl == null
                        ? Text(
                            firstName.isNotEmpty
                                ? firstName[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$firstName $lastName',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.cake, size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              birthdayString,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildStatBadge(
                        context,
                        label: "Taken",
                        value: daysTaken.toString(),
                        color: Colors.red.shade400,
                      ),
                      const SizedBox(height: 8),
                      _buildStatBadge(
                        context,
                        label: "Left",
                        value: daysLeft.toString(),
                        color: Colors.blue.shade400,
                      ),
                    ],
                  ),
                ],
              ),
              
              // ⭐️ SMOOTH ANIMATION: CrossFade between "Button" and "List"
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 300),
                sizeCurve: Curves.easeInOut,
                crossFadeState: _showProjectsSection
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                
                // STATE 1: Just the "Manage Projects" Button
                firstChild: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 16),
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _showProjectsSection = true;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.surfaceVariant,
                      foregroundColor: theme.colorScheme.onSurfaceVariant,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text("Manage Projects"),
                  ),
                ),

                // STATE 2: The Expanded Projects List
                secondChild: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                           Text(
                            "Currently in:",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[600],
                            ),
                          ),
                          // Retract Button
                          IconButton(
                            icon: const Icon(Icons.expand_less),
                            tooltip: "Retract",
                            onPressed: () {
                              setState(() {
                                _showProjectsSection = false;
                              });
                            },
                          ),
                        ],
                      ),
                      
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('projects')
                            .where('memberUids', arrayContains: _selectedUserId)
                            .snapshots(),
                        builder: (context, projectSnapshot) {
                          final projects =
                              projectSnapshot.hasData ? projectSnapshot.data!.docs : [];
                          
                          if (projects.isEmpty) {
                             return const Padding(
                               padding: EdgeInsets.only(bottom: 12),
                               child: Text("Not in any projects yet.", 
                                 style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)
                               ),
                             );
                          }

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              children: projects.map((doc) =>
                                  _buildProjectCard(context, doc, isDarkMode)).toList(),
                            ),
                          );
                        },
                      ),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            _showAddProjectDialog(
                              context,
                              userId: _selectedUserId!,
                              firstName: firstName,
                              lastName: lastName,
                              avatarUrl: avatarUrl,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.assignment_add, size: 20),
                          label: const Text(
                            "Assign to Project",
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatBadge(
    BuildContext context, {
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "$label: ",
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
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

          // 2. User Filter Dropdown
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
                          return DropdownMenuItem<String>(
                            value: doc.id,
                            child: Text(
                              "$firstName $lastName",
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }),
                      ],
                      onChanged: (val) {
                        setState(() {
                          _selectedUserId = val;
                          _showProjectsSection = false; // Reset Visibility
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

          // ⭐️ 4. User Stats HUD (Only shows if user selected)
          _buildUserStatsHeader(context),

          const SizedBox(height: 4),

          // 5. Holiday List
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