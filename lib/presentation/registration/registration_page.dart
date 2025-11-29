import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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



bool _isLoading = false;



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
      });
      return;
    }

    if (password.length < 6) {
      setState(() {
        _errorMessage = "ERROR: Password must be at least 6 characters.";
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
  'birthday': null,                  // No birthday yet
  'gender': 'unspecified',           // Default option
  'avatarUrl': null,                 // Can be added later

  'role': 'user',
  'profileCompleted': false,         // Becomes true when user fills details

  'createdAt': FieldValue.serverTimestamp(),
  'updatedAt': FieldValue.serverTimestamp(),
});

      //  4. Send Verification Email (Activation Logic)
      if (!user.emailVerified) {
        await user.sendEmailVerification();
      }

      // 5. Show Success Dialog & Redirect to Login
      // We don't log them in immediately; we ask them to verify first.
      if (mounted) {
        // Sign out immediately so they can't access the app until they login again
        await FirebaseAuth.instance.signOut();

        _showVerificationDialog(context, email);
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        if (e.code == 'email-already-in-use') {
          _errorMessage = "ERROR: The account already exists for that email.";
        } else if (e.code == 'weak-password') {
          _errorMessage = "ERROR: The password provided is too weak.";
        } else {
          _errorMessage = "ERROR: ${e.message}";
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = "ERROR: $e";
      });
    }
     finally {
    setState(() {
      _isLoading = false; // hide loading spinner
    });
  }
  }

  //  Helper to show the verification dialog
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
              context.pop(); // Close dialog
              context.goNamed('login'); // Go to Login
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
      appBar: AppBar(
        title: const Text('EAST WOLF', style: TextStyle(fontSize: 39)),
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
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Icon / Logo
                Align(
                  alignment: Alignment.center,
                  child: Icon(Icons.event_available_outlined, size: 48),
                ),
                const SizedBox(height: 16),

                // 2. Title & Subtitle
                Center(
                  child: Text(
                    "Sign Up For Free.",
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    "Create your free account in seconds.",
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                // 3. Email Field
                Text("Email Address", style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: "Enter your email...",
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 20),

                // 4. Password Field
                Text("Password", style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                TextFormField(
                  controller: passwordController,
                  obscureText: !_isPasswordVisible,
                  decoration: InputDecoration(
                    hintText: "Enter your password",
                    prefixIcon: const Icon(Icons.lock_outline),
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
                const SizedBox(height: 20),

                // 5. Confirm Password Field
                Text(
                  "Password Confirmation",
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: confirmPasswordController,
                  obscureText: !_isConfirmPasswordVisible,
                  decoration: InputDecoration(
                    hintText: "Confirm your password",
                    prefixIcon: const Icon(Icons.vpn_key_outlined),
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
                    focusedBorder: _errorMessage != null
                        ? OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.red),
                          )
                        : null,
                  ),
                ),

                // 6. Error Message Box
                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEB), // Light red background
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.red,
                        ),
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
                ],

                const SizedBox(height: 32),

                // 7. Sign Up Button
               ElevatedButton(
  onPressed: _isLoading ? null : () => _onSubmitRegister(),
  child: _isLoading
      ? const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2,
          ),
        )
      : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Text("Sign Up"),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward, size: 20),
          ],
        ),
),

                const SizedBox(height: 40),

                // 8. Bottom Link (Back to Login)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Already have an account? ",
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 17),
                    ),
                    TextButton(
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.goNamed('login');
                        }
                      },
                      child: Text(
                        "Sign In.",
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: theme.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
