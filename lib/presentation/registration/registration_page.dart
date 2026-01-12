import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  late TextEditingController emailController;
  late TextEditingController passwordController;
  late TextEditingController confirmPasswordController;

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  String? _errorMessage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> register(
    String email,
    String password,
    String confirmPassword,
    BuildContext context,
  ) async {
    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });

    // 1. Local Validation
    if (password != confirmPassword) {
      setState(() {
        _errorMessage = "ERROR: Passwords do not match!";
        _isLoading = false;
      });
      return;
    }

    if (password.length < 6) {
      setState(() {
        _errorMessage = "ERROR: Password must be at least 6 characters.";
        _isLoading = false;
      });
      return;
    }

    try {
      // 2. Create User in Firebase Auth
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      User? user = userCredential.user;

      if (user == null) throw Exception("Registration failed.");

      // 3. Create User Document in Firestore
      await FirebaseFirestore.instance.collection("users").doc(user.uid).set({
        'firstName': '',
        'lastName': '',
        'birthday': null,
        'gender': 'unspecified',
        'avatarUrl': null,
        'role': 'user',
        'profileCompleted': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // 4. Send Verification Email
      if (!user.emailVerified) {
        await user.sendEmailVerification();
      }

      // 5. Show Success Dialog
      if (mounted) {
        await FirebaseAuth.instance.signOut();
        _showVerificationDialog(context, email);
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        if (e.code == 'email-already-in-use') {
          _errorMessage = "The account already exists for that email.";
        } else if (e.code == 'weak-password') {
          _errorMessage = "The password provided is too weak.";
        } else {
          _errorMessage = e.message;
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = "$e";
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showVerificationDialog(BuildContext context, String email) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Verify your email"),
        content: Text(
          "We've sent a verification link to:\n$email\n\nPlease check your inbox and click the link to activate your account.",
        ),
        actions: [
          TextButton(
            onPressed: () {
              context.pop();
              context.goNamed('login');
            },
            child: const Text("Go to Login"),
          ),
        ],
      ),
    );
  }

  void _onSubmitRegister() {
    register(
      emailController.text.trim(),
      passwordController.text,
      confirmPasswordController.text,
      context,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // ⭐️ FIX: Force the back button to be standard size (24)
        // This overrides the 'size: 48' from your global AppTheme
        iconTheme: IconThemeData(
          color: theme.appBarTheme.iconTheme?.color ?? theme.iconTheme.color,
          size: 24, 
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Container(
              decoration: BoxDecoration(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                iconSize: 28,
                padding: const EdgeInsets.all(8),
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
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 1. LOGO
                SvgPicture.asset(
                  'assets/east_wolf_logo.svg',
                  height: 100, 
                  colorFilter: ColorFilter.mode(
                    theme.colorScheme.onSurface,
                    BlendMode.srcIn,
                  ),
                ),

                const SizedBox(height: 24),

                // 2. Title
                Text(
                  "Sign Up For Free.",
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),

                // Subtitle
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    "Create your free account in seconds.",
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      height: 1.3,
                      fontSize: 15,
                      color: theme.textTheme.titleMedium?.color?.withOpacity(0.8),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // 3. Inputs
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- Email ---
                    Text(
                      "Email Address",
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        hintText: "Enter your email...",
                        prefixIcon: Icon(Icons.email_outlined,
                            color: theme.primaryColor),
                        filled: true,
                        isDense: true,
                        contentPadding: const EdgeInsets.all(14),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // --- Password ---
                    Text(
                      "Password",
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: passwordController,
                      obscureText: !_isPasswordVisible,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        hintText: "Enter your password",
                        prefixIcon: Icon(Icons.lock_outline,
                            color: theme.primaryColor),
                        filled: true,
                        isDense: true,
                        contentPadding: const EdgeInsets.all(14),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                          onPressed: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // --- Confirm Password ---
                    Text(
                      "Password Confirmation",
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: confirmPasswordController,
                      obscureText: !_isConfirmPasswordVisible,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _onSubmitRegister(),
                      decoration: InputDecoration(
                        hintText: "Confirm your password",
                        prefixIcon: Icon(Icons.vpn_key_outlined,
                            color: theme.primaryColor),
                        filled: true,
                        isDense: true,
                        contentPadding: const EdgeInsets.all(14),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isConfirmPasswordVisible
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                          onPressed: () {
                            setState(() {
                              _isConfirmPasswordVisible =
                                  !_isConfirmPasswordVisible;
                            });
                          },
                        ),
                        enabledBorder: _errorMessage != null
                            ? OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Colors.red),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),

                // 4. Error Message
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
                ],

                const SizedBox(height: 32),

                // 5. Sign Up Button
                ElevatedButton(
                  onPressed: _isLoading ? null : () => _onSubmitRegister(),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 1,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Sign Up",
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontSize: 16, // Use your new theme size (18) or 16
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, size: 20),
                          ],
                        ),
                ),

                const SizedBox(height: 24),

                // ⭐️ REMOVED: Google Button
                // ⭐️ REMOVED: "Already have an account?" link
                
                // Extra padding at bottom
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}