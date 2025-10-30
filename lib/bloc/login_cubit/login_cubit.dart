import 'package:east_wolf_calendar_app/domain/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit({required this.authRepository}) : super(LoginState());
  final AuthRepository authRepository;

  void emailChanged(String emailData) => emit(LoginState(email: emailData));

  Future<void> register() async {
    debugPrint('Register called....');

      debugPrint('AuthRepo is null....');
      await authRepository.register(
        email: 'vladcardosi@gmail.com',
        password: '1234abcdsa',
      );
    }
}
