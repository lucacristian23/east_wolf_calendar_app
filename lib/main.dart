import 'package:east_wolf_calendar_app/app/view/app_bloc_providers.dart';
import 'package:east_wolf_calendar_app/app/view/app_repository_providers.dart';
import 'package:flutter/material.dart';
import 'package:appwrite/appwrite.dart';

import 'package:east_wolf_calendar_app/app/routing/app_router.dart';

// Import your own router and providers


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Initialize Appwrite client
  final client = Client()
    ..setEndpoint('https://cloud.appwrite.io/v1') // or your region-specific endpoint
    ..setProject('6900c257003507eea0ab'); // ✅ your project ID

  final account = Account(client);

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
        // 🔹 Pass Appwrite instances down via Providers if needed
        return AppRepositoryProviders(
          client: client,
          account: account,
          child: AppBlocProviders(child: child ?? const SizedBox()),
        );
      },
    );
  }
}








