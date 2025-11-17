
import 'package:east_wolf_calendar_app/app/themes/app_theme.dart';
import 'package:east_wolf_calendar_app/bloc/theme_cubit/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:east_wolf_calendar_app/app/app.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // your generated options



void main() async {
  WidgetsFlutterBinding.ensureInitialized();
await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // ✅ Initialize Appwrite client
  final client = Client()
    ..setEndpoint(Environment.appwritePublicEndpoint)
    ..setProject(Environment.appwriteProjectId);

  final account = Account(client);

  // ✅ Always clear current session on app start (so hot restart logs you out)
  try {
    await account.deleteSession(sessionId: 'current');
    debugPrint('✅ Session cleared on app start');
  } catch (e) {
    debugPrint('ℹ️ No active session to clear or already logged out: $e');
  }

  runApp(
    // ⭐️ --- 1. PROVIDE THE THEME CUBIT HERE --- ⭐️
    // It must be ABOVE the MaterialApp so MaterialApp can listen to it.
    BlocProvider(
      create: (context) => ThemeCubit(),
      child: MainApp(
        client: client,
        account: account,
      ),
    ),
  );
}

class MainApp extends StatelessWidget {
  final Client client;
  final Account account;

  const MainApp({
    super.key,
    required this.client,
    required this.account,
  });

  @override
  Widget build(BuildContext context) {
    // ⭐️ --- 2. LISTEN TO THE THEME CUBIT HERE --- ⭐️
    return BlocBuilder<ThemeCubit, bool>(
      builder: (context, isDarkMode) {
        // ⭐️ --- 3. RETURN MATERIAL APP FROM THE BUILDER --- ⭐️
        return MaterialApp.router(
          routerConfig: router, // Make sure 'router' is defined/imported
          debugShowCheckedModeBanner: false,

          // ⭐️ --- 4. APPLY THEMES BASED ON CUBIT STATE --- ⭐️
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,

          builder: (context, child) {
            // Your existing provider setup is perfect and stays here.
            // It provides services to your app's *pages*.
            return AppRepositoryProviders(
              client: client,
              account: account,
              // If you added ThemeCubit to AppBlocProviders, you can
              // remove it from there now, as it's provided here.
              child: AppBlocProviders(child: child ?? const SizedBox()),
            );
          },
        );
      },
    );
  }
}






