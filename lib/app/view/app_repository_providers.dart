import 'package:east_wolf_calendar_app/domain/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appwrite/appwrite.dart';

class AppRepositoryProviders extends StatelessWidget {
  final Widget child;
  final Client client;   // ✅ Adăugat
  final Account account; // ✅ Adăugat

  const AppRepositoryProviders({
    super.key,
    required this.child,
    required this.client,
    required this.account,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => AuthRepository()),
        RepositoryProvider<Client>.value(value: client),   // ✅ Adăugat
        RepositoryProvider<Account>.value(value: account), // ✅ Adăugat
      ],
      child: child,
    );
  }
}
