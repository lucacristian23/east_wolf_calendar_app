import 'package:east_wolf_calendar_app/app/routing/app_router.dart';
import 'package:east_wolf_calendar_app/app/view/app_bloc_providers.dart';
import 'package:east_wolf_calendar_app/app/view/app_repository_providers.dart';
import 'package:flutter/material.dart';

// how servers works;
// how an API works;
// how the client app connects and communicates with the server;
// async await flttter
void main() {
  runApp(MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return AppRepositoryProviders(
          child: AppBlocProviders(child: child ?? SizedBox()),
        );
      },
    );
  }
}
