part of 'login_cubit.dart';

class LoginState {
  final User? user;

  const LoginState({this.user});

  LoginState copyWith({User? user}) {
    return LoginState(user: user ?? this.user);
  }
}
