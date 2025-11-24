
import 'package:east_wolf_calendar_app/app/routing/app_router.dart';
import 'package:east_wolf_calendar_app/app/themes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart'; 
import 'firebase_options.dart';
import 'bloc/bloc.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Create LoginCubit
  final loginCubit = LoginCubit();

  // Initialize cubit synchronously with the current Firebase user
  loginCubit.setUser(FirebaseAuth.instance.currentUser);

  // Listen for Firebase auth changes
  FirebaseAuth.instance.authStateChanges().listen((firebaseUser) {
    loginCubit.setUser(firebaseUser);
  });

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider<LoginCubit>.value(value: loginCubit),
        BlocProvider<DataCubit>(create: (_) => DataCubit()),
        BlocProvider<PastDataCubit>(create: (_) => PastDataCubit()),
      ],
      child: const MainApp(),
    ),
  );
}


class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  // ⭐️ 1. Hold the router instance so it persists across rebuilds
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    // ⭐️ 2. Initialize it ONLY ONCE here
    _router = appRouter(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, bool>(
      builder: (context, isDarkMode) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerConfig: _router,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
        );
      },
    );
  }
}