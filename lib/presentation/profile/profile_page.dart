import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/app/app.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/confirmation%20dialog/confirmation_dialog.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:east_wolf_calendar_app/components.dart/components.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';


class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  User? loggedInUser;
  final ImagePicker _picker = ImagePicker();
  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      loggedInUser = user;
    }
  }

  // ---------------------------------------------------------------------------
  // 1. AVATAR UPLOAD LOGIC
  // ---------------------------------------------------------------------------
  Future<void> _updateProfilePicture() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );

      if (pickedFile == null) return;

      setState(() => _isUploadingImage = true);

      File imageFile = File(pickedFile.path);
      String extension = imageFile.path.split('.').last;

      final storageRef = FirebaseStorage.instance
          .ref()
          .child('user_avatars')
          .child('${user.uid}.$extension');

      final metadata = SettableMetadata(contentType: 'image/jpeg');
      await storageRef.putFile(imageFile, metadata);
      final String downloadUrl = await storageRef.getDownloadURL();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({'avatarUrl': downloadUrl});

      if (mounted) {
         showInstantSnackBar(context, 'Profile photo updated!', backgroundColor: Colors.green);
      }
    } catch (e) {
      debugPrint("Error updating avatar: $e");
    } finally {
      if (mounted) setState(() => _isUploadingImage = false);
    }
  }

  // ---------------------------------------------------------------------------
  // 2. SHOW EDIT MODAL LOGIC
  // ---------------------------------------------------------------------------
  Future<void> _showEditProfileSheet(Map<String, dynamic> userData) async {
    final bool? result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true, 
      backgroundColor: Colors.transparent,
      useRootNavigator: true, 
      builder: (context) => _EditProfileSheet(userData: userData),
    );

    if (result == true && mounted) {
        showInstantSnackBar(context, 'Profile updated successfully!', backgroundColor: Colors.green);
    }
  }

  // ---------------------------------------------------------------------------
  // LOGOUT LOGIC
  // ---------------------------------------------------------------------------
 Future<void> _confirmLogout(BuildContext context) async {
  final shouldLogout = await showDialog<bool>(
    context: context,
    builder: (context) => ConfirmationDialog(
      title: 'Confirm Logout',
      message: 'Are you sure you want to log out of your account?',
      confirmLabel: 'Yes, log out',
      confirmColor: Colors.redAccent,
      // Instead of calling _logout directly here, we return true to the awaiter
      onConfirm: () => Navigator.pop(context, true),
    ),
  );

  if (shouldLogout == true) {
    await _logout(context);
  }
}

  Future<void> _logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      context.read<LoginCubit>().logout();
      if (mounted) context.goNamed('login');
    } catch (e) {
      // Handle error
    }
  }

  // ---------------------------------------------------------------------------
  // UI BUILD
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Profile",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        actions: [
          // ⭐️ Only Theme Toggle remains here
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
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
                      ? const Icon(Icons.light_mode_rounded,
                          key: ValueKey('moonIcon'), color: Colors.yellow)
                      : const Icon(Icons.dark_mode_rounded,
                          key: ValueKey('sun'), color: Colors.indigo),
                ),
                onPressed: () {
                  context.read<ThemeCubit>().toggleTheme();
                },
              ),
            ),
          ),
        ],
      ),
      body: currentUser == null
          ? const Center(child: Text('No user logged in.'))
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // STREAM BUILDER (Avatar & Name)
                  StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(currentUser.uid)
                        .snapshots(),
                    builder: (context, snapshot) {
                      String firstName = "";
                      String lastName = "";
                      String? avatarUrl;
                      
                      Map<String, dynamic> userData = {};

                      if (snapshot.hasData && snapshot.data!.exists) {
                        final data = snapshot.data!.data() as Map<String, dynamic>;
                        userData = data;
                        firstName = data['firstName'] ?? "";
                        lastName = data['lastName'] ?? "";
                        avatarUrl = data['avatarUrl'];
                      }

                      return Column(
                        children: [
                          // 1. AVATAR
                          GestureDetector(
                            onTap: _isUploadingImage ? null : _updateProfilePicture,
                            child: Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: theme.colorScheme.primary.withOpacity(0.5),
                                      width: 2,
                                    ),
                                  ),
                                  child: CircleAvatar(
                                    radius: 50,
                                    backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                                    backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
                                    child: _isUploadingImage 
                                      ? const CircularProgressIndicator()
                                      : (avatarUrl == null
                                        ? Icon(Icons.person, size: 50, color: theme.colorScheme.primary)
                                        : null),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primary,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: theme.scaffoldBackgroundColor, width: 2),
                                  ),
                                  child: const Icon(Icons.camera_alt, color: Colors.white, size: 14),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // 2. NAME
                          GestureDetector(
                            onTap: () => _showEditProfileSheet(userData),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "$firstName $lastName".trim().isEmpty
                                      ? "User"
                                      : "$firstName $lastName",
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 22,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.edit_rounded, 
                                  size: 18, 
                                  color: theme.colorScheme.primary.withOpacity(0.7)
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 4),

                          // Email
                          Text(
                            currentUser.email ?? 'No email',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: isDarkMode
                                  ? Colors.white70
                                  : Colors.grey[700],
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 30),

                  // STATS & LISTS
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BlocBuilder<DataCubit, List<Holiday>>(
                        builder: (context, futureHolidays) {
                          return BlocBuilder<PastDataCubit, List<Holiday>>(
                            builder: (context, pastHolidays) {
                              final daysTook = getTotalDays(context);
                              final daysLeft = 21 - daysTook;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // ⭐️ NEW STAT HUD BAR
                                  StatHudBar(
                                    daysTook: daysTook,
                                    daysLeft: daysLeft,
                                  ),
                                  
                                  const SizedBox(height: 30),

                                  HolidaysBox(
                                    title: 'Future Days Off',
                                    data: futureHolidays,
                                    routeName: allFutureDaysRouteName,
                                  ),

                                  // const SizedBox(height: 5),

                                  if (pastHolidays.isEmpty)
  Padding(
    padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 16),
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        // Adapts to light/dark mode for the correct subtle grey effect
        color: isDarkMode 
            ? Colors.white.withOpacity(0.05) 
            : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDarkMode 
              ? Colors.white.withOpacity(0.1) 
              : Colors.grey.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Center(
        child: Text(
          'No past holidays booked.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ),
  )
                                  else
                                    HolidaysBox(
                                      title: 'Past Days Off',
                                      data: pastHolidays,
                                      routeName: allPastDaysRouteName,
                                      isFuture: false,
                                    ),
                                ],
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),

                  // ⭐️ 3. LOGOUT BUTTON (Relocated to bottom)
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: () => _confirmLogout(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.red.withOpacity(0.1),
                        foregroundColor: Colors.redAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.logout),
                      label: const Text(
                        "Log Out",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
  
  int getTotalDays(BuildContext context) {
      final futureHolidays = context.read<DataCubit>().state;
      final pastHolidays = context.read<PastDataCubit>().state;
      final all = [...futureHolidays, ...pastHolidays];
      
      return all.fold(0, (sum, h) {
        if (h.isReviewed && !h.isApproved) return sum;
        return sum + h.endDate.difference(h.startDate).inDays + 1;
      });
  }
}

// -----------------------------------------------------------------------------
// NEW: STATS HUD BAR (With "Days" Text)
// -----------------------------------------------------------------------------
class StatHudBar extends StatelessWidget {
  final int daysTook;
  final int daysLeft;
  final int totalDays;

  const StatHudBar({
    super.key,
    required this.daysTook,
    required this.daysLeft,
    this.totalDays = 21,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    final cardBackground = isDarkMode ? const Color(0xFF1E1E22) : Colors.white;
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    final subTextColor = isDarkMode ? Colors.white54 : Colors.grey;

    final double percent = (daysLeft / totalDays).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: cardBackground,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // LEFT: DAYS USED
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "DAYS USED", // ⭐️ Updated Text
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: subTextColor,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "$daysTook",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: textColor,
                      height: 1.0,
                    ),
                  ),
                ],
              ),

              // RIGHT: DAYS LEFT
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "DAYS LEFT", // ⭐️ Updated Text
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: subTextColor,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "$daysLeft",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: theme.primaryColor,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 16),

          // THE BAR
          Container(
            height: 12,
            width: double.infinity,
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              color: isDarkMode ? const Color(0xFF2C2C2E) : Colors.grey[200],
              borderRadius: BorderRadius.circular(6),
            ),
            child: Stack(
              children: [
                FractionallySizedBox(
                  widthFactor: percent,
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.primaryColor,
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: theme.primaryColor.withOpacity(0.5),
                          blurRadius: 6,
                          offset: const Offset(0, 0),
                        ),
                      ],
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
// EDIT PROFILE BOTTOM SHEET
// -----------------------------------------------------------------------------
class _EditProfileSheet extends StatefulWidget {
  final Map<String, dynamic> userData;

  const _EditProfileSheet({required this.userData});

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late TextEditingController _firstController;
  late TextEditingController _lastController;
  late TextEditingController _birthdayController;
  late TextEditingController _genderController;
  
  String? _selectedGender;
  DateTime? _selectedDate;
  bool _isLoading = false;

  final List<String> _genders = ['Male', 'Female', 'Other', 'Unspecified'];

  @override
  void initState() {
    super.initState();
    _firstController = TextEditingController(text: widget.userData['firstName']);
    _lastController = TextEditingController(text: widget.userData['lastName']);
    
    // Setup Gender
    _selectedGender = widget.userData['gender'];
    _genderController = TextEditingController(text: _selectedGender ?? '');

    // Setup Birthday
    if (widget.userData['birthday'] != null) {
      Timestamp t = widget.userData['birthday'];
      _selectedDate = t.toDate();
      _birthdayController = TextEditingController(
          text: DateFormat('yyyy-MM-dd').format(_selectedDate!));
    } else {
      _birthdayController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _firstController.dispose();
    _lastController.dispose();
    _birthdayController.dispose();
    _genderController.dispose();
    super.dispose();
  }

  void _showCupertinoDatePicker(BuildContext context) {
    FocusScope.of(context).unfocus(); 

    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 250,
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Column(
          children: [
            SizedBox(
              height: 190,
              child: CupertinoDatePicker(
                initialDateTime: _selectedDate ?? DateTime.now().subtract(const Duration(days: 365 * 18)),
                mode: CupertinoDatePickerMode.date,
                maximumDate: DateTime.now(),
                minimumDate: DateTime(1900),
                onDateTimeChanged: (val) {
                  setState(() {
                    _selectedDate = val;
                    _birthdayController.text = DateFormat('yyyy-MM-dd').format(val);
                  });
                },
              ),
            ),
            CupertinoButton(
              child: const Text('Done'),
              onPressed: () => Navigator.of(context).pop(),
            )
          ],
        ),
      ),
    );
  }

  void _showCupertinoGenderPicker(BuildContext context) {
    FocusScope.of(context).unfocus(); 

    final int initialIndex = _selectedGender != null 
        ? _genders.indexOf(_selectedGender!) 
        : 0;
    
    final int safeIndex = initialIndex != -1 ? initialIndex : 0;

    if (_selectedGender == null) {
      setState(() {
        _selectedGender = _genders[0];
        _genderController.text = _genders[0];
      });
    }

    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 250,
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Column(
          children: [
            SizedBox(
              height: 190,
              child: CupertinoPicker(
                itemExtent: 32,
                scrollController: FixedExtentScrollController(initialItem: safeIndex),
                onSelectedItemChanged: (index) {
                  setState(() {
                    _selectedGender = _genders[index];
                    _genderController.text = _genders[index];
                  });
                },
                children: _genders.map((g) => Center(child: Text(g))).toList(),
              ),
            ),
            CupertinoButton(
              child: const Text('Done'),
              onPressed: () => Navigator.of(context).pop(),
            )
          ],
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
          'firstName': _firstController.text.trim(),
          'lastName': _lastController.text.trim(),
          'gender': _selectedGender,
          'birthday': _selectedDate != null ? Timestamp.fromDate(_selectedDate!) : null,
        });
      }
      
      if (mounted) Navigator.pop(context, true); 
      
    } catch (e) {
      debugPrint("Error saving profile: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.only(
        left: 24, 
        right: 24, 
        top: 24, 
        bottom: bottomPadding + 24
      ),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1C1C1E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            Text(
              "Edit Profile",
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: _firstController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofocus: true,
              decoration: InputDecoration(
                labelText: "First Name",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _lastController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: "Last Name",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _genderController,
              readOnly: true,
              onTap: () => _showCupertinoGenderPicker(context),
              decoration: InputDecoration(
                labelText: "Gender",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.wc),
                suffixIcon: const Icon(Icons.arrow_drop_down),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _birthdayController,
              readOnly: true,
              onTap: () => _showCupertinoDatePicker(context),
              decoration: InputDecoration(
                labelText: "Birthday",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.cake_outlined),
                suffixIcon: const Icon(Icons.calendar_today_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _isLoading ? null : _saveProfile,
                child: _isLoading 
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text("Save Changes", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
