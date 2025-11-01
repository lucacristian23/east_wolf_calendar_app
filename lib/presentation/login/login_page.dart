import 'package:east_wolf_calendar_app/app/routing/routing.dart';
import 'package:east_wolf_calendar_app/bloc/login_cubit/login_cubit.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

class LoginPage extends StatefulWidget {
  final Account account; // contul Appwrite, trecut din widget principal
  const LoginPage({super.key, required this.account});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late TextEditingController emailController;
  late TextEditingController passwordController;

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

  Future<void> login(String email, String password) async {
  try {
    // Creează sesiunea
    await widget.account.createEmailPasswordSession(
      email: email,
      password: password,
    );

    // Obține datele userului
    final user = await widget.account.get();
    print(user.toMap());
    setState(() {
      loggedInUser = user;
    });
context.read<LoginCubit>().setUser(user.email);

    _showSuccessDialog(email);
  } catch (e) {
    _showErrorDialog(e.toString());
  }
}


  Future<void> register(String email, String password) async {
    try {
      await widget.account.create(
        userId: ID.unique(),
        email: email,
        password: password,
      );
      await login(email, password);
    } catch (e) {
      _showErrorDialog(e.toString());
    }
  }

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

  void _showSuccessDialog(String email) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Succes!', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Text('Email-ul introdus este:\n$email'),
          actions: [
            TextButton(
              onPressed: () {
                context
                  ..pop()
                  ..goNamed(calendarRouteName);
              },
              child: const Text('Continuă'),
            ),
          ],
        );
      },
    );
  }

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

  void _onSubmitLogin() {
    login(emailController.text, passwordController.text);
  }

  void _onSubmitRegister() {
    register(emailController.text, passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EAST WOLF', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, fontFamily: 'OpenSans')),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(loggedInUser != null ? 'Logged in as ${loggedInUser!.email}' : 'Not logged in'),
            const SizedBox(height: 30),
            const Text('Email', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextFormField(
              controller: emailController,
              decoration: InputDecoration(
                hintText: 'Enter email',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: const Color(0xFFF5F6FA),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Password', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextFormField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(
                hintText: 'Enter password',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: const Color(0xFFF5F6FA),
              ),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(onPressed: _onSubmitLogin, child: const Text('Login')),
                const SizedBox(width: 16),
                ElevatedButton(onPressed: _onSubmitRegister, child: const Text('Register')),
                const SizedBox(width: 16),
                ElevatedButton(onPressed: logout, child: const Text('Logout')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
