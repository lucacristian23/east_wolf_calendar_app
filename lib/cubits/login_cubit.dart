import 'package:flutter_bloc/flutter_bloc.dart';

class LoginCubit extends Cubit<String> {
  LoginCubit() : super('');

  void emailChanged(String emailData) => emit(emailData);
}