part of 'login_cubit.dart';

class LoginState {
  final String? email;

  const LoginState({this.email});

  LoginState copyWith({String? email}) {
    return LoginState(email: email ?? this.email);
  }

  @override
  String toString() => 'LoginState(email: $email)';
}



// part of 'login_cubit.dart';

// class LoginState {
//   final String? email;

//   const LoginState({this.email});

//   LoginState copyWith({String? email}) {
//     return LoginState(email: email ?? this.email);
//   }

//   @override
//   String toString() => 'LoginState(email: $email)';
// }
