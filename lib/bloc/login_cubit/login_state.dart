part of 'login_cubit.dart';

class LoginState {
  final User? user;

  const LoginState({this.user});

  LoginState copyWith({User? user}) {
    return LoginState(
      user: user ?? this.user,
    );
  }

  @override
  String toString() => 'LoginState(user: $user)';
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
