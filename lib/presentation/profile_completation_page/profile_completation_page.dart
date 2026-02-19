import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/confirmation%20dialog/confirmation_dialog.dart';
import 'package:east_wolf_calendar_app/utils/common_widgets/snackbar_utils/snackbar_utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/cupertino.dart'; // Added for iOS scroller
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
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

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmationDialog(
        title: 'Confirm Logout',
        message: 'Are you sure you want to log out of your account?',
        confirmLabel: 'Yes, log out',
        cancelLabel: 'Cancel',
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

  // ⭐️ iOS Cupertino Scroller Method
  // 1. Updated Date Picker Method
void _showDatePicker(BuildContext context) {
  final theme = Theme.of(context);
  DateTime tempDate = _selectedDate ?? DateTime.now().subtract(const Duration(days: 365 * 18));

  showCupertinoModalPopup(
    context: context,
    builder: (context) => Container(
      height: 320,
      color: theme.scaffoldBackgroundColor,
      child: Column(
        children: [
          Container(
            height: 50,
            decoration: BoxDecoration(
              color: theme.dividerColor.withOpacity(0.05),
              border: Border(bottom: BorderSide(color: theme.dividerColor, width: 0.5)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 16.0),
                  child: Text(
                    "Birthdate", 
                    style: TextStyle(
                      fontWeight: FontWeight.bold, 
                      fontSize: 16,
                      // ⭐️ Title color now uses theme primary color
                      color: theme.primaryColor,
                      decoration: TextDecoration.none, // Removes weird lines
                    )
                  ),
                ),
                CupertinoButton(
                  child: const Text("Done", style: TextStyle(fontWeight: FontWeight.bold)),
                  onPressed: () {
                    setState(() {
                      _selectedDate = tempDate;
                      // ⭐️ Format changed to DD-MM-YYYY
                      _birthdayController.text = DateFormat('dd-MM-yyyy').format(tempDate);
                    });
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: CupertinoTheme(
              data: CupertinoThemeData(
                brightness: theme.brightness,
                textTheme: CupertinoTextThemeData(
                  dateTimePickerTextStyle: TextStyle(
                    color: theme.textTheme.bodyLarge?.color, 
                    fontSize: 20,
                  ),
                ),
              ),
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: tempDate,
                maximumDate: DateTime.now(),
                minimumYear: 1900,
                onDateTimeChanged: (DateTime newDate) {
                  tempDate = newDate;
                },
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

  Future<void> _onSubmit() async {
    _errorTimer?.cancel();
    setState(() => _errorMessage = null);

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();

    if (firstName.isEmpty || lastName.isEmpty || _selectedGender == null || _selectedDate == null) {
      setState(() => _errorMessage = "Please fill in all fields to continue.");
      _errorTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) setState(() => _errorMessage = null);
      });
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("No user logged in.");

      String? avatarUrl;
      if (_selectedImage != null) {
        final String extension = _selectedImage!.path.split('.').last;
        final storageRef = FirebaseStorage.instance.ref().child('user_avatars').child('${user.uid}.$extension');
        await storageRef.putFile(_selectedImage!, SettableMetadata(contentType: 'image/jpeg'));
        avatarUrl = await storageRef.getDownloadURL();
      }

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'firstName': firstName,
        'lastName': lastName,
        'gender': _selectedGender,
        'birthday': Timestamp.fromDate(_selectedDate!),
        'avatarUrl': avatarUrl,
        'profileCompleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final role = userDoc.data()?['role'] ?? 'user';

      if (mounted) {
        if (role == 'admin') {
          context.go('/admin');
        } else {
          context.go('/calendar');
        }
      }
    } catch (e) {
      if (mounted) setState(() => _errorMessage = "Error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputDecoration _getInputDecoration({required String hintText, required IconData prefixIcon, required ThemeData theme, bool isError = false}) {
    return InputDecoration(
      hintText: hintText,
      prefixIcon: Icon(prefixIcon, color: theme.primaryColor),
      filled: true,
      isDense: true,
      contentPadding: const EdgeInsets.all(14),
      enabledBorder: isError ? OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red)) : null,
      focusedBorder: isError ? OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red)) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    final bool showFirstError = _errorMessage != null && _firstNameController.text.trim().isEmpty;
    final bool showLastError = _errorMessage != null && _lastNameController.text.trim().isEmpty;
    final bool showGenderError = _errorMessage != null && _selectedGender == null;
    final bool showDateError = _errorMessage != null && _selectedDate == null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        // ⭐️ LOGOUT ON THE LEFT
        leading: Padding(
          padding: const EdgeInsets.only(left: 12.0),
          child: Center(
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.white.withOpacity(0.08) : Colors.grey.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                iconSize: 18,
                padding: EdgeInsets.zero,
                icon: Icon(Icons.logout_rounded, color: isDarkMode ? Colors.redAccent : Colors.red),
                onPressed: () => _confirmLogout(context),
              ),
            ),
          ),
        ),
        // ⭐️ THEME TOGGLE ON THE RIGHT
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.white.withOpacity(0.08) : Colors.grey.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                iconSize: 18,
                padding: EdgeInsets.zero,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: isDarkMode
                      ? const Icon(Icons.light_mode_rounded, key: ValueKey('light'), color: Colors.yellow)
                      : const Icon(Icons.dark_mode_rounded, key: ValueKey('dark'), color: Colors.indigo),
                ),
                onPressed: () => context.read<ThemeCubit>().toggleTheme(),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              Text("Complete Profile.", style: theme.textTheme.headlineSmall?.copyWith(fontSize: 32, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text("Tell us a bit about yourself to get started.", textAlign: TextAlign.center, style: theme.textTheme.titleMedium?.copyWith(fontSize: 15, color: theme.textTheme.titleMedium?.color?.withOpacity(0.8))),
              const SizedBox(height: 28),
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(color: theme.scaffoldBackgroundColor, shape: BoxShape.circle, border: Border.all(color: theme.primaryColor.withOpacity(0.5), width: 2), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))]),
                      child: ClipOval(child: _selectedImage != null ? Image.file(_selectedImage!, fit: BoxFit.cover) : Icon(Icons.account_circle_outlined, size: 80, color: theme.iconTheme.color?.withOpacity(0.5))),
                    ),
                    Positioned(bottom: 0, right: 0, child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: theme.primaryColor, shape: BoxShape.circle, border: Border.all(color: theme.scaffoldBackgroundColor, width: 3)), child: const Icon(Icons.camera_alt_rounded, size: 20, color: Colors.white))),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("First Name", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 6),
                  TextFormField(controller: _firstNameController, textCapitalization: TextCapitalization.words, decoration: _getInputDecoration(hintText: "Enter your first name", prefixIcon: Icons.badge_outlined, theme: theme, isError: showFirstError)),
                  const SizedBox(height: 16),
                  Text("Last Name", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 6),
                  TextFormField(controller: _lastNameController, textCapitalization: TextCapitalization.words, decoration: _getInputDecoration(hintText: "Enter your last name", prefixIcon: Icons.badge_outlined, theme: theme, isError: showLastError)),
                  const SizedBox(height: 16),
                  Text("Gender", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _selectedGender,
                    items: _genders.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                    onChanged: (val) => setState(() => _selectedGender = val),
                    decoration: _getInputDecoration(hintText: "Select your gender", prefixIcon: Icons.wc_outlined, theme: theme, isError: showGenderError),
                    dropdownColor: theme.scaffoldBackgroundColor,
                  ),
                  const SizedBox(height: 16),
                  Text("Date of Birth", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _birthdayController,
                    readOnly: true,
                    onTap: () => _showDatePicker(context),
                    decoration: _getInputDecoration(hintText: "Select your birthday", prefixIcon: Icons.cake_outlined, theme: theme, isError: showDateError),
                  ),
                ],
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.red.withOpacity(0.5))), child: Row(children: [const Icon(Icons.error_outline, color: Colors.red, size: 20), const SizedBox(width: 8), Expanded(child: Text(_errorMessage!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 12)))]))
              ] else ...[
                const SizedBox(height: 32),
              ],
              ElevatedButton(
                onPressed: _isLoading ? null : _onSubmit,
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: _isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text("Save & Continue", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)), SizedBox(width: 8), Icon(Icons.arrow_forward_rounded, size: 20)]),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
