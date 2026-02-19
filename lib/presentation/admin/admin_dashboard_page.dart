import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/components.dart/admin_filter_chip.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday_record.dart';
import 'package:east_wolf_calendar_app/presentation/admin/admin%20user%20details%20page/admin_user_details_page.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/confirmation%20dialog/confirmation_dialog.dart';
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
  List<HolidayRecord> _allHolidays = [];
  List<HolidayRecord> _filteredHolidays = [];
  Map<String, Map<String, dynamic>> _userMap = {};
  List<Map<String, dynamic>> _filteredUsers = [];

  bool _isLoading = true;
  bool _showFilters = false;
  String? _errorMessage;

  StreamSubscription? _holidaySubscription;

  String _selectedFilter = 'All'; 
  String _selectedSort = 'Latest'; 
  String? _selectedUserId; 
  
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isUserSearchActive = false;

  static const Color brandIndigo = Color(0xFF6366F1);

  @override
  void initState() {
    super.initState();
    _initDataStream();
    
    _searchFocusNode.addListener(() {
      setState(() {
        _isUserSearchActive = _searchFocusNode.hasFocus;
        if (_isUserSearchActive && _searchController.text.isEmpty) {
          _filterUsers('');
        }
      });
    });
  }
  
  @override
  void dispose() {
    _holidaySubscription?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _initDataStream() async {
    setState(() => _isLoading = true);
    try {
      final usersSnapshot = await FirebaseFirestore.instance.collection('users').get();
      _userMap = {
        for (var doc in usersSnapshot.docs) 
          doc.id: {...doc.data(), 'uid': doc.id} 
      };

      _holidaySubscription = FirebaseFirestore.instance
          .collection('holidays')
          .snapshots()
          .listen((snapshot) {
            final holidays = snapshot.docs
                .map((doc) => HolidayRecord.fromMap(doc.data(), doc.id))
                .toList();

            if (mounted) {
              setState(() {
                _allHolidays = holidays;
                _filteredUsers = _userMap.values.toList(); 
                _applyFilters();
                _isLoading = false;
              });
            }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _applyFilters() {
    List<HolidayRecord> temp = List.from(_allHolidays);

    if (_selectedUserId != null) {
      temp = temp.where((h) => h.userId == _selectedUserId).toList();
    }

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
      default:
        break;
    }

    if (_selectedSort == 'Latest') {
      temp.sort((a, b) => b.startDate.compareTo(a.startDate));
    } else {
      temp.sort((a, b) => a.startDate.compareTo(b.startDate));
    }

    setState(() {
      _filteredHolidays = temp;
    });
  }

  void _filterUsers(String query) {
    if (query.isEmpty) {
      setState(() => _filteredUsers = _userMap.values.toList());
      return;
    }
    final lowerQuery = query.toLowerCase();
    setState(() {
      _filteredUsers = _userMap.values.where((user) {
        final first = (user['firstName'] ?? '').toString().toLowerCase();
        final last = (user['lastName'] ?? '').toString().toLowerCase();
        final email = (user['email'] ?? '').toString().toLowerCase();
        return first.contains(lowerQuery) || last.contains(lowerQuery) || email.contains(lowerQuery);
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
    });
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
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: isDarkMode ? Colors.white10 : Colors.grey[200],
                child: IconButton(
                  iconSize: 16,
                  padding: EdgeInsets.zero,
                  icon: Icon(Icons.logout, color: isDarkMode ? Colors.white70 : brandIndigo),
                  onPressed: () => _confirmLogout(context),
                ),
              ),
            ),
            const Expanded(child: Center(child: Text("Admin Dashboard", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)))),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: isDarkMode ? Colors.white10 : Colors.grey[200],
              child: IconButton(
                iconSize: 16,
                padding: EdgeInsets.zero,
                icon: Icon(isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined, color: isDarkMode ? Colors.yellow : Colors.indigo),
                onPressed: () => context.read<ThemeCubit>().toggleTheme(),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          BlocBuilder<LoginCubit, LoginState>(
            builder: (context, state) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(state.user?.email ?? 'Admin', style: theme.textTheme.titleMedium),
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    decoration: InputDecoration(
                      hintText: "Search user...",
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty ? IconButton(icon: const Icon(Icons.clear), onPressed: _clearSearch) : null,
                      filled: true,
                      fillColor: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: _filterUsers,
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 48,
                  width: 48,
                  child: GestureDetector(
                    onTap: () => setState(() => _showFilters = !_showFilters),
                    child: Container(
                      decoration: BoxDecoration(
                        color: _showFilters ? brandIndigo : (isDarkMode ? Colors.grey[800] : Colors.grey[200]),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.filter_list, 
                        size: 20, 
                        color: _showFilters ? Colors.white : (isDarkMode ? Colors.white70 : Colors.black87)
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _filterChip('All', brandIndigo),
                    const SizedBox(width: 8),
                    _filterChip('Pending', brandIndigo),
                    const SizedBox(width: 8),
                    _filterChip('Approved', brandIndigo),
                    const SizedBox(width: 8),
                    _filterChip('Rejected', brandIndigo),
                    const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text("|", style: TextStyle(color: Colors.grey))),
                    _sortChip('Latest', theme.colorScheme.secondary),
                    const SizedBox(width: 8),
                    _sortChip('Earliest', theme.colorScheme.secondary),
                  ],
                ),
              ),
            ),
            crossFadeState: _showFilters ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),

          const SizedBox(height: 12),
          
          Expanded(
            child: Stack(
              children: [
                Column(
                  children: [
                    _buildUserStatsHeader(context),
                    Expanded(
                      child: _isLoading 
                        ? const Center(child: CircularProgressIndicator())
                        : _filteredHolidays.isEmpty
                          ? const Center(child: Text("No holidays found."))
                          : ListView.builder(
                              padding: const EdgeInsets.only(bottom: 100),
                              itemCount: _filteredHolidays.length,
                              itemBuilder: (context, index) {
                                final hr = _filteredHolidays[index];
                                final h = Holiday(
                                  id: hr.id,
                                  startDate: hr.startDate,
                                  endDate: hr.endDate,
                                  reason: hr.reason,
                                  isReviewed: hr.isReviewed,
                                  isApproved: hr.isApproved,
                                );
                                final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
                                bool isPast = hr.endDate.isBefore(today);
                                final userData = _userMap[hr.userId] ?? {};

                                return AdminHolidayCard(
                                  key: ValueKey(hr.id),
                                  holiday: h,
                                  userData: userData,
                                  isPast: isPast,
                                  userId: hr.userId,
                                );
                              },
                            ),
                    ),
                  ],
                ),
                if (_isUserSearchActive) _buildUserSearchOverlay(isDarkMode),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, Color selectedColor) {
    final bool isSelected = _selectedFilter == label;
    return AdminFilterChip(
      label: label, 
      selectedItem: _selectedFilter, 
      onSelected: (val) { 
        setState(() { _selectedFilter = val; _applyFilters(); }); 
      }, 
      lightModeColor: isSelected ? selectedColor : const Color(0xFFEEEEEE), 
      darkModeColor: isSelected ? selectedColor : const Color(0xFF2C2C2E),
    );
  }

  Widget _sortChip(String label, Color selectedColor) {
    final bool isSelected = _selectedSort == label;
    return AdminFilterChip(
      label: label, 
      selectedItem: _selectedSort, 
      onSelected: (val) { 
        setState(() { _selectedSort = val; _applyFilters(); }); 
      }, 
      lightModeColor: isSelected ? selectedColor : const Color(0xFFEEEEEE), 
      darkModeColor: isSelected ? selectedColor : const Color(0xFF2C2C2E),
    );
  }

  Widget _buildUserSearchOverlay(bool isDarkMode) {
    if (_filteredUsers.isEmpty) {
      return const SizedBox.shrink(); 
    }

    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() { 
          _isUserSearchActive = false; 
          _searchFocusNode.unfocus(); 
        }),
        child: Container(
          color: Colors.black54,
          child: Column(
            children: [
              Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.4
                ),
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: isDarkMode ? const Color(0xFF2C2C2E) : Colors.white, 
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16))
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _filteredUsers.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    if (index >= _filteredUsers.length) return const SizedBox.shrink();
                    
                    final user = _filteredUsers[index];
                    final String firstName = user['firstName'] ?? '';
                    final String initials = firstName.isNotEmpty ? firstName[0] : '?';

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: user['avatarUrl'] != null 
                            ? NetworkImage(user['avatarUrl']) 
                            : null,
                        child: user['avatarUrl'] == null ? Text(initials) : null,
                      ),
                      title: Text("${user['firstName'] ?? ''} ${user['lastName'] ?? ''}"),
                      subtitle: Text(user['email'] ?? ""),
                      onTap: () => _selectUser(
                        user['uid'], 
                        "${user['firstName'] ?? ''} ${user['lastName'] ?? ''}"
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserStatsHeader(BuildContext context) {
    if (_selectedUserId == null || !_userMap.containsKey(_selectedUserId)) {
      return const SizedBox.shrink();
    }
    
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final userData = _userMap[_selectedUserId!]!;
    
    final userHolidays = _allHolidays
        .where((h) => h.userId == _selectedUserId && h.isApproved)
        .toList();
    
    final int daysTaken = userHolidays.fold(
      0, (sum, h) => sum + h.endDate.difference(h.startDate).inDays + 1
    );

    final String firstName = userData['firstName'] ?? '';
    final String initials = firstName.isNotEmpty ? firstName[0] : '?';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF2C2C2E) : Colors.white, 
        borderRadius: BorderRadius.circular(16), 
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
        ]
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30, 
                backgroundImage: userData['avatarUrl'] != null 
                    ? NetworkImage(userData['avatarUrl']) 
                    : null, 
                child: userData['avatarUrl'] == null ? Text(initials) : null
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, 
                  children: [
                    Text(
                      "${userData['firstName'] ?? 'User'} ${userData['lastName'] ?? ''}", 
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                    ),
                    Text(
                      userData['email'] ?? "", 
                      style: const TextStyle(fontSize: 13, color: Colors.grey)
                    ),
                  ]
                ),
              ),
              Column(children: [
                _buildStatBadge("Taken", daysTaken.toString(), Colors.red),
                const SizedBox(height: 8),
                _buildStatBadge("Left", (21 - daysTaken).toString(), Colors.blue),
              ])
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context, 
                MaterialPageRoute(
                  builder: (ctx) => AdminUserDetailsPage(
                    userId: _selectedUserId!, 
                    userData: userData
                  )
                )
              ),
              icon: const Icon(Icons.person_search_rounded, size: 18),
              label: const Text("See All Info"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1), 
                foregroundColor: Theme.of(context).primaryColor, 
                elevation: 0, 
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStatBadge(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withOpacity(0.5))),
      child: Text("$label: $value", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmationDialog(
        title: 'Confirm Logout',
        message: 'Are you sure you want to log out of your account?',
        confirmLabel: 'Yes, log out',
        cancelLabel: 'Stay logged in',
        icon: Icons.logout_rounded,
        confirmColor: Colors.redAccent,
        onConfirm: () => Navigator.pop(context, true),
      ),
    );

    if (shouldLogout == true) {
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        context.read<LoginCubit>().logout();
        context.goNamed('login');
      }
    }
  }
}

class AdminHolidayCard extends StatefulWidget {
  final Holiday holiday;
  final Map<String, dynamic> userData;
  final bool isPast;
  final String userId;

  const AdminHolidayCard({
    super.key,
    required this.holiday,
    required this.userData,
    required this.isPast,
    required this.userId,
  });

  @override
  State<AdminHolidayCard> createState() => _AdminHolidayCardState();
}

class _AdminHolidayCardState extends State<AdminHolidayCard> {
  bool _isExpanded = false;

  Future<void> _updateStatus(bool approved) async {
    try {
      await FirebaseFirestore.instance
          .collection('holidays')
          .doc(widget.holiday.id)
          .update({'isReviewed': true, 'isApproved': approved});
      
      if (mounted) {
        setState(() => _isExpanded = false);
        showInstantSnackBar(
          context, 
          approved ? '✅ Approved!' : '🚫 Rejected!',
          backgroundColor: approved ? Colors.green : Colors.red
        );
      }
    } catch (e) {
      if (mounted) showInstantSnackBar(context, 'Error: $e', backgroundColor: Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    String statusText = widget.holiday.isReviewed 
        ? (widget.holiday.isApproved ? "APPROVED" : "REJECTED") 
        : "PENDING REVIEW";
    Color statusColor = widget.holiday.isReviewed 
        ? (widget.holiday.isApproved ? const Color(0xFF00C853) : const Color(0xFFD50000)) 
        : const Color(0xFFFFAB00);

    final Widget dragHandle = Container(
      width: 36,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.4),
        borderRadius: BorderRadius.circular(2),
      ),
    );

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E22) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.08),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundImage: widget.userData['avatarUrl'] != null 
                      ? NetworkImage(widget.userData['avatarUrl']) : null,
                  child: widget.userData['avatarUrl'] == null 
                      ? Text(widget.userData['firstName']?[0] ?? '?', style: const TextStyle(fontSize: 12)) : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "${widget.userData['firstName'] ?? 'User'} ${widget.userData['lastName'] ?? ''}",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (ctx) => AdminUserDetailsPage(userId: widget.userId, userData: widget.userData))
                  ),
                  icon: const Icon(Icons.person_search_rounded, size: 18),
                  label: const Text("Profile", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF6366F1),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _DateSquare(date: widget.holiday.startDate, isDarkMode: isDarkMode, label: "START"),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("REASON", style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.0)),
                      const SizedBox(height: 4),
                      Text(
                        widget.holiday.reason.isEmpty ? "No reason provided" : widget.holiday.reason,
                        style: TextStyle(fontSize: 13, color: isDarkMode ? Colors.white70 : Colors.black87),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _DateSquare(date: widget.holiday.endDate, isDarkMode: isDarkMode, label: "END"),
              ],
            ),
          ),

          GestureDetector(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: _isExpanded ? 56 : 40, 
              decoration: BoxDecoration(
                color: _isExpanded ? const Color(0xFF2C2C2E) : statusColor,
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20)),
              ),
              child: _isExpanded
                  ? Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => _updateStatus(true),
                            child: const Center(child: Text("APPROVE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11))),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _isExpanded = false),
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            width: 60,
                            alignment: Alignment.center,
                            child: dragHandle,
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () => _updateStatus(false),
                            child: const Center(child: Text("REJECT", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 11))),
                          ),
                        ),
                      ],
                    )
                  : Stack(
                      alignment: Alignment.center,
                      children: [
                        Center(
                          child: Text(
                            statusText, 
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1.2)
                          ),
                        ),
                        Positioned(
                          bottom: 4,
                          child: Opacity(
                            opacity: 0.6,
                            child: dragHandle,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateSquare extends StatelessWidget {
  final DateTime date;
  final bool isDarkMode;
  final String label;

  const _DateSquare({
    required this.date,
    required this.isDarkMode,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final squareColor = isDarkMode ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7);
    return Container(
      width: 60, height: 60,
      decoration: BoxDecoration(
        color: squareColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDarkMode ? Colors.white10 : Colors.black.withOpacity(0.05)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(DateFormat('MMM').format(date).toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.redAccent)),
          Text(DateFormat('d').format(date), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: isDarkMode ? Colors.white : Colors.black87, height: 1.0)),
        ],
      ),
    );
  }
}

class ProjectAssignmentSheet extends StatefulWidget {
  final String userId;
  final Map<String, dynamic> userData;
  const ProjectAssignmentSheet({super.key, required this.userId, required this.userData});

  @override
  State<ProjectAssignmentSheet> createState() => ProjectAssignmentSheetState();
}

class ProjectAssignmentSheetState extends State<ProjectAssignmentSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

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
      decoration: BoxDecoration(color: isDarkMode ? const Color(0xFF1C1C1E) : Colors.white, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
      child: Column(
        children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[400], borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text("Assign Projects", style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                Text("for ${widget.userData['firstName']} ${widget.userData['lastName']}", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              ]),
              IconButton(onPressed: () => _createNewProject(context), icon: const Icon(Icons.add_circle, size: 32), color: theme.colorScheme.primary),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
            decoration: InputDecoration(hintText: "Search projects...", prefixIcon: const Icon(Icons.search), filled: true, fillColor: isDarkMode ? Colors.white10 : Colors.grey[100], border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('projects').orderBy('createdAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final projects = snapshot.data!.docs.where((doc) => (doc['name'] as String).toLowerCase().contains(_searchQuery)).toList();
                return ListView.separated(
                  itemCount: projects.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) {
                    final data = projects[index].data() as Map<String, dynamic>;
                    final bool isAssigned = (data['memberUids'] as List).contains(widget.userId);
                    return ListTile(
                      title: Text(data['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Switch(
                            value: isAssigned,
                            onChanged: (v) async {
                              final ref = FirebaseFirestore.instance.collection('projects').doc(projects[index].id);
                              if (v) {
                                await ref.update({'memberUids': FieldValue.arrayUnion([widget.userId]), 'members': FieldValue.arrayUnion([userObject])});
                              } else {
                                final members = List<Map<String, dynamic>>.from(data['members'])..removeWhere((m) => m['uid'] == widget.userId);
                                await ref.update({'memberUids': FieldValue.arrayRemove([widget.userId]), 'members': members});
                              }
                            },
                          ),
                          IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red, size: 16), onPressed: () => _deleteProject(context, projects[index].id, data['name'])),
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

  Future<void> _createNewProject(BuildContext context) async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("New Project"),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          ElevatedButton(onPressed: () {
            FirebaseFirestore.instance.collection('projects').add({'name': controller.text.trim(), 'createdAt': FieldValue.serverTimestamp(), 'memberUids': [], 'members': []});
            Navigator.pop(ctx);
          }, child: const Text("Create")),
        ],
      ),
    );
  }

  Future<void> _deleteProject(BuildContext context, String id, String name) async {
    final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(title: const Text("Delete?"), content: Text("Delete $name?"), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("No")), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Yes"))]));
    if (confirm == true) await FirebaseFirestore.instance.collection('projects').doc(id).delete();
  }
}