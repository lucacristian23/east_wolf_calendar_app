import 'package:east_wolf_calendar_app/app/config/environment.dart';
import 'package:east_wolf_calendar_app/app/view/app_bloc_providers.dart';
import 'package:east_wolf_calendar_app/app/view/app_repository_providers.dart';
import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';
import 'package:east_wolf_calendar_app/app/routing/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
    MainApp(
      client: client,
      account: account,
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
    return MaterialApp.router(
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        // 🔹 Provide Appwrite client + account to the rest of the app
        return AppRepositoryProviders(
          client: client,
          account: account,
          child: AppBlocProviders(child: child ?? const SizedBox()),
        );
      },
    );
  }
}






