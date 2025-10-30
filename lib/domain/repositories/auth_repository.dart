import 'package:appwrite/models.dart';
import 'package:east_wolf_calendar_app/domain/repositories/appwrite_repository.dart';
import 'package:flutter/material.dart';

class AuthRepository extends AppWriteRepository {
  Future<User?> register({
    required String email,
    required String password,
  }) async {
    try {
      debugPrint('[AuthRepository] register');
      final user = await account.create(
        userId: '1',
        email: email,
        password: password,
      );

      return user;
    } catch (e) {
      debugPrint('[AuthRepository] Error registering account $e');
    }
    return null;
  }
}
