import 'package:east_wolf_calendar_app/app/routing/routes.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LoginPage extends StatefulWidget {
   // Assuming Account is your Appwrite account service
  const LoginPage({super.key,});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late TextEditingController emailController;
  late TextEditingController passwordController;
  bool _isPasswordVisible = false; // For password toggle

  models.User? loggedInUser;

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
  Future<void> login(
    String email,
    String password,
    BuildContext context,
  ) async {
    try {
      // 1. Sign in
      UserCredential credential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

      User? user = credential.user;

      print("ATENTIE!");
      print("ATENTIE!");
      print(user);
      if (user == null) {
        throw Exception("User login failed.");
      }

      // 2. Fetch user role from Firestore
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .get();
      print("USERDOC:");
      print(userDoc);
      final role = userDoc['role'] ?? "user";

      // 3. Update LoginCubit (you used Appwrite user, now pass Firebase user)
      context.read<LoginCubit>().setUser(user);

      // 4. Navigate according to Firestore role
      if (role == "admin") {
        context.goNamed(adminRouteName);
      } else {
        context.goNamed(calendarRouteName);
      }
    } catch (e) {
      _showErrorDialog(e.toString());
    }
  }

  // ✅ Register new user method (Unchanged, but no longer called by UI)
  // Future<void> register(
  //   String email,
  //   String password,
  //   BuildContext context,
  // ) async {
  //   try {
  //     await widget.account.create(
  //       userId: ID.unique(),
  //       email: email,
  //       password: password,
  //     );
  //     await login(email, password, context);
  //   } catch (e) {
  //     _showErrorDialog(e.toString());
  //   }
  // }

  // ✅ Logout method
  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      setState(() {
        loggedInUser = null;
      });
    } catch (e) {
      _showErrorDialog(e.toString());
    }
  }

  // ✅ Show success dialog
  void _showSuccessDialog(
    BuildContext context,
    String email,
    models.User user,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Succes!',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text('Email-ul introdus este:\n$email'),
          actions: [
            TextButton(
              onPressed: () {
                final isAdmin = user.labels.contains('admin');
                context.pop(); // close the dialog

                if (isAdmin) {
                  context.goNamed(adminRouteName); // your admin route
                } else {
                  context.goNamed(calendarRouteName);
                }
              },
              child: const Text('Continuă'),
            ),
          ],
        );
      },
    );
  }

  // ✅ Show error dialog
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Eroare!',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Ok'),
            ),
          ],
        );
      },
    );
  }

  // ✅ Wire login to context
  void _onSubmitLogin() {
    login(emailController.text, passwordController.text, context);
  }

  // 🔥 MODIFIED: This now prints to console as requested
  void _onSubmitRegister() {
    print('Sign Up button pressed!');
    // You can re-enable your registration logic here when ready:
    // register(emailController.text, passwordController.text, context);
  }

  // 🆕 NEW: Handler for Forgot Password
  void _onForgotPassword() {
    print('Forgot Password pressed!');
    // Implement your forgot password logic here
  }

  // 🆕 NEW: Handler for Social Logins
  void _onSocialLogin(String provider) {
    print('$provider login pressed!');
    // Implement your social login logic here
  }

  // 🆕 NEW: Helper widget for social login buttons
  Widget _buildSocialButton({
    required Widget child,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 80,
        height: 56,
        decoration: BoxDecoration(
          color: const Color(0xFFF5F6FA), // Light grey fill
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(child: child),
      ),
    );
  }

  // 🔥 REBUILT: The new build method
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // ⭐️ --- Removed all local color constants ---
    // const primaryColor = Color(0xFF6C25FF);
    // const textFieldFillColor = Color(0xFFF5F6FA);

    return Scaffold(
      // The theme will now automatically color this
      // backgroundColor: Colors.white,
      appBar: AppBar(
        // The theme automatically handles all styling
        // backgroundColor: Colors.white,
        // elevation: 0,
        title: const Text('EAST WOLF', style: TextStyle(fontSize: 39)),
        // centerTitle: true, // Also handled by the theme

        // ⭐️ --- KEPT THE THEME TOGGLE BUTTON ---
        actions: [
          IconButton(
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, animation) {
                // Only fade, no rotation
                return FadeTransition(opacity: animation, child: child);
              },
              child: theme.brightness == Brightness.dark
                  ? const Icon(
                      Icons.light_mode_outlined,
                      key: ValueKey('moonIcon'),
                    )
                  : const Icon(key: ValueKey('sun'), Icons.dark_mode_outlined),
            ),

            onPressed: () {
              // Call the cubit to toggle the theme

              context.read<ThemeCubit>().toggleTheme();
            },
          ),
        ],
        // --- END OF THEME TOGGLE BUTTON ---
      ),
      // --- END OF APPBAR ---
      body: SafeArea(
        child: SingleChildScrollView(
          // Padding vertical set to 16 since AppBar adds space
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
                    Icons.event_available_outlined, // Professional icon
                    // color: primaryColor, // ⭐️ Removed: Handled by theme
                    size: 48, // Size is fine to keep
                  ),
                ),
                const SizedBox(height: 16), // Your new spacing
                // 2. Title and Subtitle
                Center(
                  // Your new layout
                  child: Text(
                    "Let's Log In.",
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 34,
                    ),
                  ),
                ),
                const SizedBox(height: 16), // Your new spacing
                Center(
                  child: Text(
                    // Your updated subtitle
                    "Plan your holidays easier than ever before!",
                    style: theme.textTheme.titleMedium, // ⭐️ Use theme
                  ),
                ),
                const SizedBox(height: 52), // Your new spacing
                // 3. Email Field
                Text(
                  "Email Address",
                  style: theme.textTheme.titleMedium, // ⭐️ Use theme
                ),
                const SizedBox(height: 8),
                // --- Email Field ---
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: "Enter your email...",
                    prefixIcon: Icon(Icons.email_outlined),
                    // ⭐️ No styling needed — uses inputDecorationTheme from your ThemeData
                  ),
                ),

                const SizedBox(height: 20),

                // --- Password Label ---
                Text(
                  "Password",
                  style: theme.textTheme.titleMedium, // ⭐️ Uses themed text
                ),

                const SizedBox(height: 8),

                // --- Password Field ---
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

                const SizedBox(height: 32),

                // 5. Log In Button
                ElevatedButton(
                  onPressed: _onSubmitLogin,
                  // ⭐️ Style handled by theme
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Log In", // Your new text
                        // ⭐️ Style handled by theme
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 20),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // ⭐️ --- Social Logins section is removed, as per your layout ---

                // 7. Bottom Links
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account?",
                      style: theme.textTheme.bodyMedium?.copyWith(
                        // color: const Color.fromARGB(255, 251, 251, 251),
                        fontSize: 18,
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          logout(), // Your new action, ensure 'registrationRouteName' is imported
                      child: Text(
                        "Sign Up.",
                        style: theme.textTheme.bodyMedium?.copyWith(
                          // color: const Color.fromARGB(255, 211, 209, 209),
                          fontSize: 17,
                        ),
                        // ⭐️ Style handled by theme
                      ),
                    ),
                  ],
                ),
                // ⭐️ --- "Forgot Password" is removed, as per your layout ---
              ],
            ),
          ),
        ),
      ),
    );
  }
}
