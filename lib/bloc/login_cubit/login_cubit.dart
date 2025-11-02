
import 'package:bloc/bloc.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(const LoginState());

  void setUser(Object user) {
    emit(state.copyWith(userData: user));
  }

  void logout() {
    emit(const LoginState());
  }
}
