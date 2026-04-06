import '../entities/user.dart';

/// Abstract auth repository.
abstract class AuthRepository {
  Future<User?> getCurrentUser();
  Stream<User?> get authStateChanges;
  Future<User> signUp({
    required String name,
    required String email,
    required String password,
  });
  Future<User> signIn({
    required String email,
    required String password,
  });
  Future<void> resetPassword(String email);
  Future<void> signOut();
}
