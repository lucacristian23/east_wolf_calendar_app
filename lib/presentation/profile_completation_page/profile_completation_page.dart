import 'dart:async';
import 'dart:io'; 
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/confirmation%20dialog/confirmation_dialog.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart'; 
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart'; 
import 'package:intl/intl.dart';
import 'package:flutter_svg/flutter_svg.dart';


class ProfileCompletationPage extends StatefulWidget {
  const ProfileCompletationPage({super.key});

  @override
  State<ProfileCompletationPage> createState() =>
      _ProfileCompletationPageState();
}

class _ProfileCompletationPageState extends State<ProfileCompletationPage> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _birthdayController = TextEditingController();

  String? _selectedGender;
  DateTime? _selectedDate;
  File? _selectedImage;
  String? _errorMessage;
  Timer? _errorTimer;
  bool _isLoading = false;

  final List<String> _genders = ['Male', 'Female', 'Other', 'Unspecified'];
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _birthdayController.dispose();
    _errorTimer?.cancel();
    super.dispose();
  }

  // Logout Logic
  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmationDialog(
        title: 'Confirm Logout',
        message: 'Are you sure you want to log out of your account?',
        confirmLabel: 'Yes, log out',
        cancelLabel: 'Cancel',
        icon: Icons.logout_rounded,
        confirmColor: Colors.redAccent, // Highlights the destructive/danger action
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

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(
        const Duration(days: 365 * 18),
      ),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return child!;
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _birthdayController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _onSubmit() async {
    _errorTimer?.cancel();

    setState(() {
      _errorMessage = null;
    });

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();

    if (firstName.isEmpty ||
        lastName.isEmpty ||
        _selectedGender == null ||
        _selectedDate == null) {
      setState(() {
        _errorMessage = "Please fill in all fields to continue.";
      });

      _errorTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _errorMessage = null;
          });
        }
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception("No user logged in.");
      }

      String? avatarUrl;

      if (_selectedImage != null) {
        try {
          if (!await _selectedImage!.exists()) {
            throw Exception("Selected file does not exist on device.");
          }

          final String extension = _selectedImage!.path.split('.').last;
          
          final storageRef = FirebaseStorage.instance
              .ref()
              .child('user_avatars')
              .child('${user.uid}.$extension');

          final metadata = SettableMetadata(
            contentType: 'image/jpeg', 
          );

          final UploadTask uploadTask = storageRef.putFile(_selectedImage!, metadata);
          final TaskSnapshot taskSnapshot = await uploadTask.whenComplete(() => null);

          if (taskSnapshot.state == TaskState.success) {
             avatarUrl = await taskSnapshot.ref.getDownloadURL();
          } else {
             throw Exception("Upload failed with state: ${taskSnapshot.state}");
          }
          
        } catch (storageError) {
          throw Exception("Image Upload Failed: $storageError");
        }
      }

      // Update Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        'firstName': firstName,
        'lastName': lastName,
        'gender': _selectedGender,
        'birthday': Timestamp.fromDate(_selectedDate!),
        'avatarUrl': avatarUrl,
        'profileCompleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Check Role
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      
      final role = userDoc.data()?['role'] ?? 'user';

      if (mounted) {
        if (role == 'admin') {
          context.go('/admin');
        } else {
          context.go('/calendar');
        }
      }

    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Error: $e";
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ⭐️ Updated Input Decoration to match Login/Register style
  InputDecoration _getInputDecoration({
    required String hintText,
    required IconData prefixIcon,
    required ThemeData theme,
    bool isError = false,
  }) {
    return InputDecoration(
      hintText: hintText,
      prefixIcon: Icon(prefixIcon, color: theme.primaryColor),
      filled: true,
      isDense: true,
      contentPadding: const EdgeInsets.all(14),
      enabledBorder: isError
          ? OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red),
            )
          : null,
      focusedBorder: isError
          ? OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red),
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    final bool showFirstError =
        _errorMessage != null && _firstNameController.text.trim().isEmpty;
    final bool showLastError =
        _errorMessage != null && _lastNameController.text.trim().isEmpty;
    final bool showGenderError =
        _errorMessage != null && _selectedGender == null;
    final bool showDateError = _errorMessage != null && _selectedDate == null;

    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // Standard icon size
        iconTheme: IconThemeData(
          color: theme.appBarTheme.iconTheme?.color ?? theme.iconTheme.color,
          size: 24, 
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Row(
              children: [
                IconButton(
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
                            Icons.light_mode_rounded,
                            key: ValueKey('moonIcon'),
                            color: Colors.yellow,
                          )
                        : const Icon(
                            Icons.dark_mode_rounded,
                            key: ValueKey('sun'),
                            color: Colors.indigo,
                          ),
                  ),
                  onPressed: () {
                    context.read<ThemeCubit>().toggleTheme();
                  },
                ),
               Padding(
  padding: const EdgeInsets.only(right: 8.0),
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
        color: isDarkMode ? Colors.redAccent : Colors.red,
      ),
      tooltip: 'Logout',
      onPressed: () => _confirmLogout(context),
    ),
  ),
),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. LOGO (Replaces Title Text)
              // SvgPicture.asset(
              //   'assets/east_wolf_logo.svg',
              //   height: 12, 
              //   colorFilter: ColorFilter.mode(
              //     theme.colorScheme.onSurface,
              //     BlendMode.srcIn,
              //   ),
              // ),

              // const SizedBox(height: 24),

              // 2. Title & Subtitle (Matched Fonts)
              Text(
                "Complete Profile.",
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
              ),
               const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  "Tell us a bit about yourself to get started.",
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    height: 1.3,
                    fontSize: 15,
                    color: theme.textTheme.titleMedium?.color?.withOpacity(0.8),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // 3. Avatar Picker
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.primaryColor.withOpacity(0.5),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: _selectedImage != null
                            ? Image.file(
                                _selectedImage!,
                                fit: BoxFit.cover,
                              )
                            : Icon(
                                Icons.account_circle_outlined,
                                size: 80,
                                color: theme.iconTheme.color?.withOpacity(0.5),
                              ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.primaryColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.scaffoldBackgroundColor,
                            width: 3,
                          ),
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // 4. Inputs
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("First Name", 
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    )
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _firstNameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: _getInputDecoration(
                      hintText: "Enter your first name",
                      prefixIcon: Icons.badge_outlined,
                      theme: theme,
                      isError: showFirstError,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text("Last Name", 
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    )
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _lastNameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: _getInputDecoration(
                      hintText: "Enter your last name",
                      prefixIcon: Icons.badge_outlined,
                      theme: theme,
                      isError: showLastError,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text("Gender", 
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    )
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _selectedGender,
                    items: _genders.map((String gender) {
                      return DropdownMenuItem<String>(
                        value: gender,
                        child: Text(gender),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      setState(() {
                        _selectedGender = newValue;
                      });
                    },
                    decoration: _getInputDecoration(
                      hintText: "Select your gender",
                      prefixIcon: Icons.wc_outlined,
                      theme: theme,
                      isError: showGenderError,
                    ),
                    dropdownColor: theme.scaffoldBackgroundColor,
                  ),
                  const SizedBox(height: 16),

                  Text("Date of Birth", 
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    )
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _birthdayController,
                    readOnly: true,
                    onTap: () => _selectDate(context),
                    decoration: _getInputDecoration(
                      hintText: "Select your birthday",
                      prefixIcon: Icons.cake_outlined,
                      theme: theme,
                      isError: showDateError,
                    ),
                  ),
                ],
              ),

              // 5. Error Message
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red.withOpacity(0.5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: Colors.red, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                const SizedBox(height: 32),
              ],
              
              // 6. Save Button
              ElevatedButton(
                onPressed: _isLoading ? null : _onSubmit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 1,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Save & Continue",
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_rounded, size: 20),
                        ],
                      ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}