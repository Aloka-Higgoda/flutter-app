import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart' hide User;

import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Supabase implementation of AuthRepository.
class AuthRepositoryImpl implements AuthRepository {
  final SupabaseClient _client = Supabase.instance.client;

  @override
  Stream<User?> get authStateChanges {
    return _client.auth.onAuthStateChange.asyncMap((event) async {
      final sbUser = event.session?.user;
      if (sbUser == null) return null;
      return _fetchProfile(sbUser.id, sbUser.email ?? '');
    });
  }

  @override
  Future<User?> getCurrentUser() async {
    final sbUser = _client.auth.currentUser;
    if (sbUser == null) return null;
    return _fetchProfile(sbUser.id, sbUser.email ?? '');
  }

  @override
  Future<User> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'name': name},
    );
    if (response.user == null) throw Exception('Sign up failed');

    // Ensure profile exists (trigger may handle this, but upsert for safety)
    await _client.from('profiles').upsert({
      'id': response.user!.id,
      'name': name,
    });

    return User(
      id: response.user!.id,
      name: name,
      email: email,
      level: 'A1',
    );
  }

  @override
  Future<User> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    if (response.user == null) throw Exception('Sign in failed');
    return _fetchProfile(response.user!.id, email);
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  @override
  Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  Future<User> _fetchProfile(String userId, String email) async {
    try {
      final profile =
          await _client.from('profiles').select().eq('id', userId).single();
      return User.fromMap(profile, email: email);
    } catch (_) {
      return User(id: userId, name: 'Scholar', email: email, level: 'A1');
    }
  }
}
