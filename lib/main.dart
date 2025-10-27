
import 'package:east_wolf_calendar_app/cubits/data_cubit.dart';
import 'package:east_wolf_calendar_app/cubits/login_cubit.dart';
import 'package:east_wolf_calendar_app/cubits/past_data_cubit.dart';
import 'package:east_wolf_calendar_app/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
Widget build(BuildContext context) {
  return MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => LoginCubit(),
      ),
      BlocProvider(
        create: (_) => DataCubit(), // 
      ),
      BlocProvider(
        create: (_) => PastDataCubit(), // 
      ),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    ),
  );
}

}
















