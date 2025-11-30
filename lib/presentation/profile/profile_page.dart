import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/app/app.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/models/holiday.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:east_wolf_calendar_app/components.dart/components.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  User? loggedInUser;
  bool _isUploading = false; // ⭐️ State to track image upload

  @override
  void initState() {
    super.initState();
    final user = context.read<LoginCubit>().state.user;
    if (user != null) {
      loggedInUser = user;
    }
  }

  // ⭐️ New Function: Pick and Update Profile Photo
  Future<void> _updateProfilePhoto(String userId) async {
    final picker = ImagePicker();
    try {
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );

      if (pickedFile == null) return;

      setState(() {
        _isUploading = true;
      });

      final File imageFile = File(pickedFile.path);
      
      // Upload to Firebase Storage
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('user_avatars')
          .child('$userId.jpg'); // Overwrite existing file

      // Robust upload: wait for completion
      final uploadTask = storageRef.putFile(imageFile);
      final snapshot = await uploadTask.whenComplete(() => null);
      
      // Get URL
      final downloadUrl = await snapshot.ref.getDownloadURL();

      // Update Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .update({'avatarUrl': downloadUrl});

      if (mounted) {
        showInstantSnackBar(context, 'Profile photo updated!');
      }

    } catch (e) {
      if (mounted) {
        showInstantSnackBar(
          context, 
          'Failed to update photo: $e',
          backgroundColor: Colors.red
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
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
      context.read<LoginCubit>().logout();
      if (mounted) context.goNamed('login');
      if (mounted) showInstantSnackBar(context, 'Logged out successfully.');
    } catch (e) {
      if (mounted) {
        showInstantSnackBar(context, 'Logout failed: $e');
      }
    }
  }

  int getTotalDays(BuildContext context) {
    final futureHolidays = context.read<DataCubit>().state;
    final pastHolidays = context.read<PastDataCubit>().state;

    int sumDays(List<Holiday> holidays) => holidays.fold(
        0, (sum, h) => sum + h.endDate.difference(h.startDate).inDays + 1);

    return sumDays(futureHolidays) + sumDays(pastHolidays);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    final boxBackgroundColor = isDarkMode 
        ? const Color(0xFF2A1635) 
        : const Color(0xFFF3E5F5);

    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 24,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Profile",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, animation) {
                return FadeTransition(opacity: animation, child: child);
              },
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
          IconButton(
            icon: const Icon(
              Icons.logout,
              size: 24,
            ),
            tooltip: 'Logout',
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      body: currentUser == null 
          ? const Center(child: Text("No user logged in"))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                children: [
                  StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(currentUser.uid)
                        .snapshots(),
                    builder: (context, snapshot) {
                      String firstName = "";
                      String lastName = "";
                      String? avatarUrl;

                      if (snapshot.hasData && snapshot.data!.exists) {
                        final data = snapshot.data!.data() as Map<String, dynamic>;
                        firstName = data['firstName'] ?? "";
                        lastName = data['lastName'] ?? "";
                        avatarUrl = data['avatarUrl'];
                      }

                      return Column(
                        children: [
                          // ⭐️ Editable Avatar Stack
                          GestureDetector(
                            onTap: _isUploading 
                                ? null 
                                : () => _updateProfilePhoto(currentUser.uid),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // The Image
                                CircleAvatar(
                                  radius: 50,
                                  backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                                  backgroundImage: avatarUrl != null 
                                      ? NetworkImage(avatarUrl) 
                                      : null,
                                  child: _isUploading
                                      ? const CircularProgressIndicator()
                                      : (avatarUrl == null
                                          ? Icon(
                                              Icons.person,
                                              size: 50,
                                              color: theme.colorScheme.primary,
                                            )
                                          : null),
                                ),
                                
                                // The Camera Badge
                                if (!_isUploading)
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: theme.scaffoldBackgroundColor,
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Full Name
                          Text(
                            "$firstName $lastName".trim().isEmpty 
                                ? "User" 
                                : "$firstName $lastName",
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                            ),
                          ),
                          
                          const SizedBox(height: 4),
                          
                          // Email
                          Text(
                            currentUser.email ?? '',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: isDarkMode ? Colors.white70 : Colors.grey[700],
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 30),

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
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      StatBubble(
                                        color: Colors.red,
                                        number: daysTook,
                                        label: 'Days Took',
                                      ),
                                      StatBubble(
                                        color: Colors.blue,
                                        number: daysLeft,
                                        label: 'Days Left',
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),

                                  HolidaysBox(
                                    title: 'Future Days Off',
                                    data: futureHolidays,
                                    routeName: allFutureDaysRouteName,
                                    backgroundColorCard: boxBackgroundColor,
                                      isFuture: true,
                                  ),

                                  const SizedBox(height: 20),

                                  if (pastHolidays.isEmpty)
                                    Center(
                                      child: Text(
                                        'No past holidays booked.',
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    )
                                  else
                                    HolidaysBox(
                                      title: 'Past Days Off',
                                      data: pastHolidays,
                                      routeName: allPastDaysRouteName,
                                      backgroundColorCard: boxBackgroundColor,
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
                ],
              ),
            ),
    );
  }
}