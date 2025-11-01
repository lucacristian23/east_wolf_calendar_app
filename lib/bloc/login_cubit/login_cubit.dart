
import 'package:flutter_bloc/flutter_bloc.dart';

part 'login_state.dart';




class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(const LoginState());

  void setUser(String email) {
    emit(state.copyWith(email: email));
  }

  void logout() {
    emit(const LoginState());
  }
}
