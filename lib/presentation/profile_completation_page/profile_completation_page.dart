import 'dart:async';
import 'dart:io'; // ⭐️ Import for File
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart'; // ⭐️ Import for Storage
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart'; // ⭐️ Import for Image Picker
import 'package:intl/intl.dart';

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

  // ⭐️ Logout Logic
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

      // Image Upload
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
          .update({
        'firstName': firstName,
        'lastName': lastName,
        'gender': _selectedGender,
        'birthday': Timestamp.fromDate(_selectedDate!),
        'avatarUrl': avatarUrl,
        'profileCompleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // ⭐️ CHECK ROLE BEFORE NAVIGATING
      // We fetch the updated user doc to check if they are an admin or regular user
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      
      final role = userDoc.data()?['role'] ?? 'user';

      if (mounted) {
        if (role == 'admin') {
          context.go('/admin'); // Send admins to dashboard
        } else {
          context.go('/calendar'); // Send regular users to calendar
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

  InputDecoration _getInputDecoration({
    required String hintText,
    required IconData prefixIcon,
    bool isError = false,
  }) {
    return InputDecoration(
      hintText: hintText,
      prefixIcon: Icon(prefixIcon),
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
      appBar: AppBar(
        title: const Text('EAST WOLF', style: TextStyle(fontSize: 39)),
        centerTitle: true,
        automaticallyImplyLeading: false,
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
                    )
                  : const Icon(key: ValueKey('sun'), Icons.dark_mode_outlined),
            ),
            onPressed: () {
              context.read<ThemeCubit>().toggleTheme();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Photo Selector
              Align(
                alignment: Alignment.center,
                child: GestureDetector(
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
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  "Complete Your Profile.",
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  "Provide your details to get started!",
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              Text("First Name", style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              TextFormField(
                controller: _firstNameController,
                textCapitalization: TextCapitalization.words,
                decoration: _getInputDecoration(
                  hintText: "Enter your first name",
                  prefixIcon: Icons.badge_outlined,
                  isError: showFirstError,
                ),
              ),
              const SizedBox(height: 20),
              Text("Last Name", style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              TextFormField(
                controller: _lastNameController,
                textCapitalization: TextCapitalization.words,
                decoration: _getInputDecoration(
                  hintText: "Enter your last name",
                  prefixIcon: Icons.badge_outlined,
                  isError: showLastError,
                ),
              ),
              const SizedBox(height: 20),
              Text("Gender", style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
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
                  isError: showGenderError,
                ),
                dropdownColor: theme.scaffoldBackgroundColor,
              ),
              const SizedBox(height: 20),
              Text("Date of Birth", style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              TextFormField(
                controller: _birthdayController,
                readOnly: true,
                onTap: () => _selectDate(context),
                decoration: _getInputDecoration(
                  hintText: "Select your birthday",
                  prefixIcon: Icons.cake_outlined,
                  isError: showDateError,
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 32),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: Colors.red),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                const SizedBox(height: 40),
              ],
              
              ElevatedButton(
                onPressed: _isLoading ? null : _onSubmit,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("Save & Continue"),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, size: 20),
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