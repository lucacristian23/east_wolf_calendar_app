import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(const LoginState());

  /// Store Firebase user
  void setUser(User? user) {
    emit(state.copyWith(user: user));
  }

  /// Logout → clear state
  void logout() {
    emit(const LoginState());
  }
}
