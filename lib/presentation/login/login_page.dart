
import 'package:east_wolf_calendar_app/app/routing/routes.dart';
import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

class LoginPage extends StatefulWidget {
  final Account account; // Assuming Account is your Appwrite account service
  const LoginPage({super.key, required this.account});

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

  // ✅ Login method (Unchanged)
  Future<void> login(String email, String password, BuildContext context) async {
    try {
      await widget.account.createEmailPasswordSession(
        email: email,
        password: password,
      );
      final user = await widget.account.get();
      setState(() {
        loggedInUser = user;
      });
      context.read<LoginCubit>().setUser(user); // Make sure you have LoginCubit
      _showSuccessDialog(context, email, user);
    } catch (e) {
      _showErrorDialog(e.toString());
    }
  }

  // ✅ Register new user method (Unchanged, but no longer called by UI)
  Future<void> register(String email, String password, BuildContext context) async {
    try {
      await widget.account.create(
        userId: ID.unique(),
        email: email,
        password: password,
      );
      await login(email, password, context);
    } catch (e) {
      _showErrorDialog(e.toString());
    }
  }

  // ✅ Logout method (Unchanged)
  Future<void> logout() async {
    try {
      await widget.account.deleteSession(sessionId: 'current');
      setState(() {
        loggedInUser = null;
      });
    } catch (e) {
      _showErrorDialog(e.toString());
    }
  }

  // ✅ Show success dialog (Unchanged)
  void _showSuccessDialog(BuildContext context, String email, models.User user) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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

  // ✅ Show error dialog (Unchanged)
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Eroare!', style: TextStyle(fontWeight: FontWeight.bold)),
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

  // ✅ Wire login to context (Unchanged)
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
    const primaryColor = Color(0xFF6C25FF); // Purple from the image
    const textFieldFillColor = Color(0xFFF5F6FA);

    return Scaffold(
      backgroundColor: Colors.white,
      // 🆕 --- ADDED APPBAR ---
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0, // Flat design
        title: const Text(
          'EAST WOLF',
          style: TextStyle(
            color: Colors.black, // Professional black text
            fontWeight: FontWeight.bold,
            fontSize: 42, // A strong, clean size
            fontFamily: 'OpenSans', // Using the font from your original code
          ),
        ),
        centerTitle: true,
      ),
      // --- END OF APPBAR ---
      body: SafeArea(
        child: SingleChildScrollView(
          // Padding vertical set to 16 since AppBar adds space
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Logo
                Align(
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.event_available_outlined, // Professional icon
                    color: primaryColor,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 16),
                
                // 2. Title and Subtitle
                Center(
                  child: Text(
                    "Let's Log In.",
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      fontSize: 30,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  // Your updated subtitle
                  "Plan your holidays easier than ever before!",
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 52),

                // 3. Email Field
                Text(
                  "Email Address",
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    // Your updated hint text
                    hintText: "Enter your email...",
                    prefixIcon: Icon(Icons.email_outlined, color: Colors.grey[600]),
                    filled: true,
                    fillColor: textFieldFillColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none, // No border
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 4. Password Field
                Text(
                  "Password",
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: passwordController,
                  obscureText: !_isPasswordVisible,
                  decoration: InputDecoration(
                    hintText: "Enter your password...",
                    prefixIcon: Icon(Icons.lock_outline, color: Colors.grey[600]),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.grey[600],
                      ),
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                    ),
                    filled: true,
                    fillColor: textFieldFillColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // 5. Log In Button
                ElevatedButton(
                  onPressed: _onSubmitLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Log In",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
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
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    TextButton(
                      onPressed: () => context.pushNamed(registrationRouteName), // This now prints to console
                      child: const Text(
                        "Sign Up.",
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.bold,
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
