import 'package:east_wolf_calendar_app/app/routing/routes.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late TextEditingController emailController;
  late TextEditingController passwordController;
  
  bool _isPasswordVisible = false;
  String? _errorMessage; // State to hold the error message

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController();
    passwordController = TextEditingController();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // ✅ Login method
  Future<void> login(BuildContext context) async {
    // Clear previous errors
    setState(() {
      _errorMessage = null;
    });

    try {
      // 1. Sign in with Firebase
      UserCredential credential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
            email: emailController.text.trim(), 
            password: passwordController.text
          );

      User? user = credential.user;

      if (user == null) {
        throw Exception("User login failed.");
      }

      // ⭐️ 2. Check if Email is Verified
      if (!user.emailVerified) {
        // Important: Sign out immediately so they aren't considered "logged in"
        await FirebaseAuth.instance.signOut();
        
        setState(() {
          _errorMessage = "Email not verified. Please check your inbox and verify your account.";
        });
        return; // Stop execution
      }

      // 3. Fetch user role from Firestore
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();

      final role = userDoc['role'] ?? "user";

      // 4. Update LoginCubit
      if (context.mounted) {
        context.read<LoginCubit>().setUser(user);
        
        // 5. Navigate according to Firestore role
        if (role == "admin") {
          context.goNamed(adminRouteName);
        } else {
          context.goNamed(calendarRouteName);
        }
      }

    } on FirebaseAuthException catch (e) {
      setState(() {
        if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') {
          _errorMessage = "Invalid email or password.";
        } else {
          _errorMessage = e.message;
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    }
  }

  void _onSubmitLogin() {
    login(context);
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
                // 1. Logo
                Align(
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.event_available_outlined,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 16), 

                // 2. Title and Subtitle
                Center(
                  child: Text(
                    "Let's Log In.",
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 34,
                    ),
                  ),
                ),
                const SizedBox(height: 16), 
                Center(
                  child: Text(
                    "Plan your holidays easier than ever before!",
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 52), 

                // 3. Email Field
                Text(
                  "Email Address",
                  style: theme.textTheme.titleMedium,
                ),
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
                Text(
                  "Password",
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: passwordController,
                  obscureText: !_isPasswordVisible,
                  decoration: InputDecoration(
                    hintText: "Enter your password...",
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

                // ⭐️ 5. Error Message Box (Matches Registration Design)
                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEB), // Light red background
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
                ],

                const SizedBox(height: 32),

                // 6. Log In Button
                ElevatedButton(
                  onPressed: _onSubmitLogin,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Log In"),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 20),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // 7. Bottom Links
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account? ",
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 18,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.pushNamed(registrationRouteName),
                      child: Text(
                        "Sign Up.",
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: theme.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}