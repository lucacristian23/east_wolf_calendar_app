
import 'package:bloc/bloc.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(const LoginState());

  /// Set the current logged-in user; user can be null when logging out
  void setUser(Object? user) {
    emit(state.copyWith(userData: user));
  }

  /// Logout by resetting the state
  void logout() {
    emit(const LoginState());
  }
}
