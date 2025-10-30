import 'package:east_wolf_calendar_app/bloc/bloc.dart';
import 'package:east_wolf_calendar_app/domain/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppBlocProviders extends StatelessWidget {
  final Widget child;
  const AppBlocProviders({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              LoginCubit(authRepository: context.read<AuthRepository>()),
        ),
        BlocProvider(
          create: (_) => DataCubit(), //
        ),
        BlocProvider(
          create: (_) => PastDataCubit(), //
        ),
      ],
      child: child,
    );
  }
}
