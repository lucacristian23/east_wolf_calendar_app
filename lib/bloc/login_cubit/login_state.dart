part of 'login_cubit.dart';

class LoginState {
  final Object? userData;

  const LoginState({this.userData});

  LoginState copyWith({Object? userData}) {
    return LoginState(
      userData: userData ?? this.userData,
    );
  }

  @override
  String toString() => 'LoginState(userData: $userData)';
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
