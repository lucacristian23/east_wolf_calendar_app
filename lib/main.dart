import 'package:east_wolf_calendar_app/app/routing/app_router.dart';
import 'package:east_wolf_calendar_app/app/themes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'bloc/bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 2. Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  // 3. Create & Initialize LoginCubit
  final loginCubit = LoginCubit();
  loginCubit.setUser(FirebaseAuth.instance.currentUser);

  FirebaseAuth.instance.authStateChanges().listen((firebaseUser) {
    loginCubit.setUser(firebaseUser);
  });

  runApp(
    MultiBlocProvider(
      providers: [
        // ⭐️ Inject 'prefs' into ThemeCubit here
        BlocProvider(create: (_) => ThemeCubit(prefs: prefs)),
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
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    // Initialize router once
    _router = appRouter(context);
  }

  @override
  Widget build(BuildContext context) {
    // ⭐️ Updated Builder: Listens for ThemeData, not bool
    return BlocBuilder<ThemeCubit, ThemeData>(
      builder: (context, theme) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerConfig: _router,
          
          // ⭐️ The 'theme' variable now holds the correct Light/Dark data
          // directly from the Cubit, so we assign it here.
          theme: theme, 
        );
      },
    );
  }
}