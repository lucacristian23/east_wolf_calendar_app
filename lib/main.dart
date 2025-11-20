
import 'package:east_wolf_calendar_app/app/routing/app_router.dart';
import 'package:east_wolf_calendar_app/app/themes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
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

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, bool>(
      builder: (context, isDarkMode) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerConfig: appRouter(context),
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
        );
      },
    );
  }
}