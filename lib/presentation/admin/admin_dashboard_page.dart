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
  
  // Cache for User Data
  Map<String, Map<String, dynamic>> _userMap = {};
  
  // List of users filtered by search query
  List<Map<String, dynamic>> _filteredUsers = [];

  bool _isLoading = true;
  String? _errorMessage;

  // Filter State
  String _selectedFilter = 'All'; 
  String _selectedSort = 'Latest'; 
  String? _selectedUserId; 
  
  // Search State
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isUserSearchActive = false;

  @override
  void initState() {
    super.initState();
    _loadData();
    
    // Listen to focus changes to show/hide user list
    _searchFocusNode.addListener(() {
      setState(() {
        _isUserSearchActive = _searchFocusNode.hasFocus;
        // If focused and text is empty, show all users
        if (_isUserSearchActive && _searchController.text.isEmpty) {
          _filterUsers('');
        }
      });
    });
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      // 1. Fetch Users first
      final usersSnapshot = await FirebaseFirestore.instance.collection('users').get();
      final userMap = {
        for (var doc in usersSnapshot.docs) 
          doc.id: {...doc.data(), 'uid': doc.id} 
      };

      // 2. Fetch Holidays
      final holidaysSnapshot = await FirebaseFirestore.instance.collection('holidays').get();
      final holidays = holidaysSnapshot.docs
          .map((doc) => HolidayRecord.fromMap(doc.data(), doc.id))
          .toList();

      if (mounted) {
        setState(() {
          _userMap = userMap;
          _filteredUsers = userMap.values.toList(); 
          _allHolidays = holidays;
          _applyFilters();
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

  void _filterUsers(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredUsers = _userMap.values.toList();
      });
      return;
    }
    
    final lowerQuery = query.toLowerCase();
    setState(() {
      _filteredUsers = _userMap.values.where((user) {
        final first = (user['firstName'] ?? '').toString().toLowerCase();
        final last = (user['lastName'] ?? '').toString().toLowerCase();
        final email = (user['email'] ?? '').toString().toLowerCase();
        return first.contains(lowerQuery) || 
               last.contains(lowerQuery) || 
               email.contains(lowerQuery);
      }).toList();
    });
  }

  void _selectUser(String? userId, String displayName) {
    setState(() {
      _selectedUserId = userId;
      _searchController.text = displayName;
      _isUserSearchActive = false;
      _searchFocusNode.unfocus(); 
      _applyFilters();
    });
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _selectedUserId = null;
      _filterUsers(''); 
      _applyFilters(); 
      
      if (!_searchFocusNode.hasFocus) {
         _searchFocusNode.requestFocus();
      }
    });
  }

  // Filter Logic (Holidays)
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

  Future<void> _approveHoliday(HolidayRecord holiday) async {
    try {
      await FirebaseFirestore.instance
          .collection('holidays')
          .doc(holiday.id)
          .update({'isReviewed': true, 'isApproved': true});
      if (mounted) {
         _updateLocalRecord(holiday, isApproved: true);
         showInstantSnackBar(context, '✅ Holiday approved!' , backgroundColor: Colors.green);
      }
    } catch (e) {
      if (mounted) showInstantSnackBar(context, '❌ Error: $e', backgroundColor: Colors.red);
    }
  }

  Future<void> _rejectHoliday(HolidayRecord holiday) async {
    try {
      await FirebaseFirestore.instance
          .collection('holidays')
          .doc(holiday.id)
          .update({'isReviewed': true, 'isApproved': false});
      if (mounted) {
         _updateLocalRecord(holiday, isApproved: false);
         showInstantSnackBar(context, '🚫 Holiday rejected!', backgroundColor: Colors.red);
      }
    } catch (e) {
      if (mounted) showInstantSnackBar(context, '❌ Error: $e', backgroundColor: Colors.red);
    }
  }
  
  void _updateLocalRecord(HolidayRecord old, {required bool isApproved}) {
    setState(() {
      final index = _allHolidays.indexWhere((h) => h.id == old.id);
      if (index != -1) {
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
          isApproved: isApproved,
        );
        _applyFilters();
      }
    });
  }

  // ---------------------------------------------------------------------------
  // 1. MANAGE PROJECTS SHEET (Uses internal widget for state)
  // ---------------------------------------------------------------------------
  void _manageProjects(BuildContext context, Map<String, dynamic> userData, String userId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, 
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _ProjectAssignmentSheet(
          userId: userId,
          userData: userData,
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // 2. PROJECT PARTICIPANTS SHEET (View & Remove Members)
  // ---------------------------------------------------------------------------
  void _showProjectParticipants(BuildContext context, Map<String, dynamic> projectData) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    final projectId = projectData['id']; 
    final members = List<Map<String, dynamic>>.from(projectData['members'] ?? []);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.5,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xFF1C1C1E) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, 
                  height: 4, 
                  decoration: BoxDecoration(
                    color: Colors.grey[400], 
                    borderRadius: BorderRadius.circular(2)
                  )
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      projectData['name'] ?? 'Project Members',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text("${members.length} members", style: TextStyle(color: Colors.grey[600])),
                ],
              ),
              const SizedBox(height: 16),
              
              Expanded(
                child: members.isEmpty 
                  ? const Center(child: Text("No members yet."))
                  : ListView.separated(
                    itemCount: members.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final m = members[index];
                      final mName = m['name'] ?? 'Unknown';
                      final mUid = m['uid'];

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundImage: m['avatarUrl'] != null ? NetworkImage(m['avatarUrl']) : null,
                          child: m['avatarUrl'] == null ? Text(mName.isNotEmpty ? mName[0] : '?') : null,
                        ),
                        title: Text(mName, style: const TextStyle(fontWeight: FontWeight.w600)),
                        trailing: IconButton(
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                          iconSize: 16,
                          icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text("Remove User"),
                                content: Text("Remove $mName from this project?"),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
                                  TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Remove", style: TextStyle(color: Colors.red))),
                                ],
                              ),
                            );

                            if (confirm == true && projectId != null) {
                              try {
                                final docSnapshot = await FirebaseFirestore.instance.collection('projects').doc(projectId).get();
                                if(docSnapshot.exists) {
                                  final currentData = docSnapshot.data() as Map<String, dynamic>;
                                  final currentMembers = List<Map<String, dynamic>>.from(currentData['members'] ?? []);
                                  currentMembers.removeWhere((mem) => mem['uid'] == mUid);
                                  
                                  await FirebaseFirestore.instance.collection('projects').doc(projectId).update({
                                    'memberUids': FieldValue.arrayRemove([mUid]),
                                    'members': currentMembers 
                                  });
                                }
                                if (context.mounted) Navigator.pop(context); 
                              } catch(e) {
                                if (context.mounted) showInstantSnackBar(context, "Error: $e", backgroundColor: Colors.red);
                              }
                            }
                          },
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

  // Helper Method
  String _generateMembersText(List<Map<String, dynamic>> members) {
    if (members.isEmpty) return "";
    final names = members.map((m) => m['name'].toString().split(' ')[0]).take(3).toList();
    final text = names.join(", ");
    if (members.length > 3) return "$text and ${members.length - 3} others";
    return "$text in this project";
  }

  // User Stats & Projects HUD
  Widget _buildUserStatsHeader(BuildContext context) {
    if (_selectedUserId == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final cardColor = isDarkMode ? const Color(0xFF2C2C2E) : Colors.white;
    final textColor = isDarkMode ? Colors.white : Colors.black87;

    final userData = _userMap[_selectedUserId!] ?? {};
    final firstName = userData['firstName'] ?? '';
    final lastName = userData['lastName'] ?? '';
    final avatarUrl = userData['avatarUrl'];
    final birthdayTs = userData['birthday'] as Timestamp?;
    
    final userHolidays = _allHolidays.where((h) => h.userId == _selectedUserId && h.isApproved).toList();
    final daysTaken = userHolidays.fold(0, (sum, h) => sum + h.endDate.difference(h.startDate).inDays + 1);
    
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
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                backgroundImage:
                    avatarUrl != null ? NetworkImage(avatarUrl) : null,
                child: avatarUrl == null
                    ? Text(
                        firstName.isNotEmpty ? firstName[0].toUpperCase() : '?',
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
                          style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildStatBadge(context, label: "Taken", value: daysTaken.toString(), color: Colors.red.shade400),
                  const SizedBox(height: 8),
                  _buildStatBadge(context, label: "Left", value: daysLeft.toString(), color: Colors.blue.shade400),
                ],
              ),
            ],
          ),
          _buildUserProjectsSection(context, userData),
        ],
      ),
    );
  }

  Widget _buildStatBadge(BuildContext context, {required String label, required String value, required Color color}) {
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
          Text("$label: ", style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500)),
          Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildUserProjectsSection(BuildContext context, Map<String, dynamic> userData) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('projects')
          .where('memberUids', arrayContains: _selectedUserId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();

        final projects = snapshot.data!.docs;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Projects",
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white70 : Colors.black87,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _manageProjects(context, userData, _selectedUserId!),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text("Manage"),
                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                ),
              ],
            ),
            
            if (projects.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  "Not assigned to any projects.",
                  style: TextStyle(color: isDarkMode ? Colors.white38 : Colors.grey),
                ),
              ),
            
            ...projects.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              // ⭐️ IMPORTANT: Add doc ID so we can delete members later
              final projectDataWithId = {...data, 'id': doc.id};
              
              final members = List<Map<String, dynamic>>.from(data['members'] ?? []);
              final otherMembers = members.where((m) => m['uid'] != _selectedUserId).toList();
              final count = otherMembers.length;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.black26 : Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isDarkMode ? Colors.white10 : Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          data['name'] ?? 'Unnamed Project',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isDarkMode ? Colors.white : Colors.black87,
                          ),
                        ),
                        if (count > 0)
                          InkWell(
                            onTap: () => _showProjectParticipants(context, projectDataWithId),
                            child: Text(
                              "See all",
                              style: TextStyle(fontSize: 12, color: theme.colorScheme.primary),
                            ),
                          ),
                      ],
                    ),
                    if (count > 0) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _ProjectFacepile(members: otherMembers, max: 3),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _generateMembersText(otherMembers),
                              style: TextStyle(fontSize: 12, color: isDarkMode ? Colors.white54 : Colors.grey[700]),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ] else
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text("Only member", style: TextStyle(fontSize: 12, color: isDarkMode ? Colors.white38 : Colors.grey)),
                      ),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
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
      if (mounted) showInstantSnackBar(context, 'Logged out successfully.', backgroundColor: Colors.purple);
    } catch (e) {
      if (mounted) {
        showInstantSnackBar(context, 'Logout failed: $e', backgroundColor: Colors.red);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
     appBar: AppBar(
  automaticallyImplyLeading: false,
  titleSpacing: 0,

  title: Row(
    children: [
      // 🔴 Logout
      Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isDarkMode
                ? Colors.white.withOpacity(0.1)
                : Colors.grey.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: IconButton(
            constraints: const BoxConstraints(),
            iconSize: 16,
            padding: EdgeInsets.zero,
            splashRadius: 18,
            icon: Icon(
              Icons.logout,
              color: isDarkMode
                  ? const Color.fromARGB(255, 66, 38, 179)
                  : Colors.red,
            ),
            tooltip: 'Logout',
            onPressed: () => _confirmLogout(context),
          ),
        ),
      ),

      // 📌 Center title
      Expanded(
        child: Center(
          child: Text(
            "Admin Dashboard",
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    ],
  ),

  // 🌗 Theme toggle
  actions: [
    Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isDarkMode
              ? Colors.white.withOpacity(0.1)
              : Colors.grey.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: IconButton(
          constraints: const BoxConstraints(),
          iconSize: 16,
          padding: EdgeInsets.zero,
          splashRadius: 18,
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (child, animation) {
              return RotationTransition(
                turns: animation,
                child: FadeTransition(opacity: animation, child: child),
              );
            },
            child: isDarkMode
                ? const Icon(
                    Icons.light_mode_outlined,
                    key: ValueKey('moonIcon'),
                    color: Colors.yellow,
                  )
                : const Icon(
                    Icons.dark_mode_outlined,
                    key: ValueKey('sun'),
                    color: Colors.indigo,
                  ),
          ),
          onPressed: () {
            context.read<ThemeCubit>().toggleTheme();
          },
        ),
      ),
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

          // ⭐️ 2. Search Bar + User List
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              decoration: InputDecoration(
                hintText: "Search user by name or email...",
                hintStyle: TextStyle(color: isDarkMode ? Colors.white54 : Colors.grey),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty || _selectedUserId != null
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: _clearSearch,
                    )
                  : null,
                filled: true,
                fillColor: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
              ),
              onChanged: _filterUsers,
            ),
          ),
          
          const SizedBox(height: 12),

          // ⭐️ 3. CONTENT AREA
          Expanded(
            child: Stack(
              children: [
                // Layer A: The Main Dashboard Content
                Column(
                  children: [
                    // Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          AdminFilterChip(label: 'All', selectedItem: _selectedFilter, onSelected: (val) { setState(() { _selectedFilter = val; _applyFilters(); }); }, lightModeColor: theme.colorScheme.primary, darkModeColor: theme.colorScheme.primary),
                          const SizedBox(width: 8),
                          AdminFilterChip(label: 'Pending', selectedItem: _selectedFilter, onSelected: (val) { setState(() { _selectedFilter = val; _applyFilters(); }); }, lightModeColor: theme.colorScheme.primary, darkModeColor: theme.colorScheme.primary),
                          const SizedBox(width: 8),
                          AdminFilterChip(label: 'Approved', selectedItem: _selectedFilter, onSelected: (val) { setState(() { _selectedFilter = val; _applyFilters(); }); }, lightModeColor: theme.colorScheme.primary, darkModeColor: theme.colorScheme.primary),
                          const SizedBox(width: 8),
                          AdminFilterChip(label: 'Rejected', selectedItem: _selectedFilter, onSelected: (val) { setState(() { _selectedFilter = val; _applyFilters(); }); }, lightModeColor: theme.colorScheme.primary, darkModeColor: theme.colorScheme.primary),
                          const SizedBox(width: 16),
                          Container(width: 1, height: 24, color: Colors.grey),
                          const SizedBox(width: 16),
                          AdminFilterChip(label: 'Latest', selectedItem: _selectedSort, onSelected: (val) { setState(() { _selectedSort = val; _applyFilters(); }); }, lightModeColor: theme.colorScheme.secondary, darkModeColor: theme.colorScheme.secondary),
                          const SizedBox(width: 8),
                          AdminFilterChip(label: 'Earliest', selectedItem: _selectedSort, onSelected: (val) { setState(() { _selectedSort = val; _applyFilters(); }); }, lightModeColor: theme.colorScheme.secondary, darkModeColor: theme.colorScheme.secondary),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // User Stats HUD
                    _buildUserStatsHeader(context),
                    
                    if (_selectedUserId != null)
                      const SizedBox(height: 4),

                    // Holiday List
                    Expanded(
                      child: _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : _errorMessage != null
                              ? Center(child: Text("Error: $_errorMessage"))
                              : _filteredHolidays.isEmpty
                                  ? Center(child: Text('No holidays found.', style: theme.textTheme.bodyMedium))
                                  : SingleChildScrollView(
                                      padding: const EdgeInsets.all(16),
                                      child: AllHolidaysAdminBox(
                                        data: _filteredHolidays,
                                        // userMap: _userMap, 
                                        backgroundColorCard: isDarkMode
                                            ? const Color(0xFF2C2C2E)
                                            : Colors.orange.shade50,
                                      ),
                                    ),
                    ),
                  ],
                ),

                // Layer B: The User Search List Overlay
                if (_isUserSearchActive)
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: () {
                         setState(() {
                           _isUserSearchActive = false;
                           _searchFocusNode.unfocus();
                         });
                      },
                      child: Container(
                        color: Colors.black54, // Dim background
                        child: Column(
                          children: [
                            Container(
                              constraints: BoxConstraints(
                                maxHeight: MediaQuery.of(context).size.height * 0.5,
                              ),
                              margin: const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                color: isDarkMode ? const Color(0xFF2C2C2E) : Colors.white,
                                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                                boxShadow: [
                                  BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4)),
                                ],
                              ),
                              child: _filteredUsers.isEmpty 
                                ? const Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: Center(child: Text("No users found")),
                                  )
                                : ListView.separated(
                                    shrinkWrap: true,
                                    itemCount: _filteredUsers.length,
                                    separatorBuilder: (_,__) => const Divider(height: 1),
                                    itemBuilder: (context, index) {
                                      final user = _filteredUsers[index];
                                      final firstName = user['firstName'] ?? '';
                                      final lastName = user['lastName'] ?? '';
                                      final email = user['email'] ?? '';
                                      final avatarUrl = user['avatarUrl'];
                                      final uid = user['uid'];

                                      return ListTile(
                                        leading: CircleAvatar(
                                          backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
                                          child: avatarUrl == null ? Text(firstName.isNotEmpty ? firstName[0] : '?') : null,
                                        ),
                                        title: Text("$firstName $lastName"),
                                        subtitle: Text(email),
                                        onTap: () => _selectUser(uid, "$firstName $lastName"),
                                      );
                                    },
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// INTERNAL WIDGET: ASSIGN PROJECTS SHEET (With Search & Delete)
// -----------------------------------------------------------------------------
class _ProjectAssignmentSheet extends StatefulWidget {
  final String userId;
  final Map<String, dynamic> userData;

  const _ProjectAssignmentSheet({
    required this.userId,
    required this.userData,
  });

  @override
  State<_ProjectAssignmentSheet> createState() => _ProjectAssignmentSheetState();
}

class _ProjectAssignmentSheetState extends State<_ProjectAssignmentSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _createNewProject(BuildContext context) async {
    final TextEditingController nameController = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Create New Project"),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: const InputDecoration(hintText: "Project Name (e.g. 'Project Alpha')"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.trim().isNotEmpty) {
                final String projectName = nameController.text.trim();
                Navigator.pop(context);
                try {
                  await FirebaseFirestore.instance.collection('projects').add({
                    'name': projectName,
                    'createdAt': FieldValue.serverTimestamp(),
                    'memberUids': [],
                    'members': [],
                  });
                  if (context.mounted) showInstantSnackBar(context, "Project created!", backgroundColor: Colors.green);
                } catch (e) {
                  if (context.mounted) showInstantSnackBar(context, "Error: $e", backgroundColor: Colors.red);
                }
              }
            },
            child: const Text("Create"),
          ),
        ],
      ),
    );
  }

  // ⭐️ DELETE PROJECT LOGIC
  Future<void> _deleteProject(BuildContext context, String projectId, String projectName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Project"),
        content: Text("Are you sure you want to delete '$projectName'? This cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Delete", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance.collection('projects').doc(projectId).delete();
        if (context.mounted) showInstantSnackBar(context, "Project deleted.", backgroundColor: Colors.grey);
      } catch (e) {
        if (context.mounted) showInstantSnackBar(context, "Error: $e", backgroundColor: Colors.red);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    final userObject = {
      'uid': widget.userId,
      'name': '${widget.userData['firstName']} ${widget.userData['lastName']}',
      'avatarUrl': widget.userData['avatarUrl'],
      'email': widget.userData['email'],
    };

    return Container(
      height: MediaQuery.of(context).size.height * 0.7, 
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1C1C1E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
          Center(
            child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[400], borderRadius: BorderRadius.circular(2))),
          ),
          const SizedBox(height: 20),
          
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Assign Projects",
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "for ${widget.userData['firstName']} ${widget.userData['lastName']}",
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
              IconButton(
                onPressed: () => _createNewProject(context),
                icon: const Icon(Icons.add_circle, size: 32),
                color: theme.colorScheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Search Bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: "Search projects...",
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: isDarkMode ? Colors.white10 : Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
            ),
            onChanged: (val) {
              setState(() {
                _searchQuery = val.toLowerCase();
              });
            },
          ),
          const SizedBox(height: 12),

          // Project List Stream
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('projects').orderBy('createdAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                
                final allDocs = snapshot.data!.docs;
                
                // Client-side filtering
                final projects = allDocs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final name = (data['name'] ?? '').toString().toLowerCase();
                  return name.contains(_searchQuery);
                }).toList();

                if (projects.isEmpty) {
                  return Center(
                    child: Text(_searchQuery.isEmpty ? "No projects created yet." : "No projects match your search."),
                  );
                }

                return ListView.separated(
                  itemCount: projects.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) {
                    final projectDoc = projects[index];
                    final projectData = projectDoc.data() as Map<String, dynamic>;
                    final projectId = projectDoc.id;
                    final projectName = projectData['name'] ?? 'Unnamed';
                    
                    final List memberUids = projectData['memberUids'] ?? [];
                    final bool isAssigned = memberUids.contains(widget.userId);

                    // ⭐️ USING LIST TILE TO ACCOMMODATE DELETE BUTTON + SWITCH
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(projectName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(isAssigned ? "Assigned" : "Not assigned", style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                      
                      // ⭐️ CUSTOM TRAILING ROW: SWITCH + TRASH ICON
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Switch(
                            value: isAssigned,
                            activeColor: theme.colorScheme.primary,
                            onChanged: (bool value) async {
                              if (value) {
                                await FirebaseFirestore.instance.collection('projects').doc(projectId).update({
                                  'memberUids': FieldValue.arrayUnion([widget.userId]),
                                  'members': FieldValue.arrayUnion([userObject])
                                });
                              } else {
                                final currentMembers = List<Map<String, dynamic>>.from(projectData['members'] ?? []);
                                currentMembers.removeWhere((m) => m['uid'] == widget.userId);
                                
                                await FirebaseFirestore.instance.collection('projects').doc(projectId).update({
                                  'memberUids': FieldValue.arrayRemove([widget.userId]),
                                  'members': currentMembers 
                                });
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          // ⭐️ DELETE BUTTON 16x16
                          IconButton(
                            constraints: const BoxConstraints(),
                            padding: EdgeInsets.zero,
                            iconSize: 16,
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () => _deleteProject(context, projectId, projectName),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectFacepile extends StatelessWidget {
  final List<Map<String, dynamic>> members;
  final int max;

  const _ProjectFacepile({required this.members, required this.max});

  @override
  Widget build(BuildContext context) {
    final display = members.take(max).toList();
    return SizedBox(
      height: 24,
      width: 24.0 + (display.length - 1) * 16.0,
      child: Stack(
        children: [
          for (int i = 0; i < display.length; i++)
            Positioned(
              left: i * 16.0,
              child: CircleAvatar(
                radius: 12,
                backgroundImage: display[i]['avatarUrl'] != null 
                    ? NetworkImage(display[i]['avatarUrl']) 
                    : null,
                child: display[i]['avatarUrl'] == null 
                    ? Text(display[i]['name'][0], style: const TextStyle(fontSize: 10)) 
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}