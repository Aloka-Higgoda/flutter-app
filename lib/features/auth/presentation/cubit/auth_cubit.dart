import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

// ── States ──

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthMessage extends AuthState {
  final String message;
  const AuthMessage(this.message);
  @override
  List<Object?> get props => [message];
}

class AuthAuthenticated extends AuthState {
  final User user;
  const AuthAuthenticated(this.user);
  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
  @override
  List<Object?> get props => [message];
}

// ── Cubit ──

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repository;
  StreamSubscription? _authSub;

  AuthCubit(this._repository) : super(AuthInitial());

  Future<void> checkAuthStatus() async {
    emit(AuthLoading());
    try {
      final user = await _repository.getCurrentUser();
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (_) {
      emit(AuthUnauthenticated());
    }

    _authSub = _repository.authStateChanges.listen((user) {
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthUnauthenticated());
      }
    });
  }

  Future<void> signUp(String name, String email, String password) async {
    emit(AuthLoading());
    try {
      final user = await _repository.signUp(
          name: name, email: email, password: password);
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthError(_cleanError(e.toString())));
    }
  }

  Future<void> signIn(String email, String password) async {
    emit(AuthLoading());
    try {
      final user =
          await _repository.signIn(email: email, password: password);
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthError(_cleanError(e.toString())));
    }
  }

  Future<void> resetPassword(String email) async {
    emit(AuthLoading());
    try {
      await _repository.resetPassword(email);
      emit(const AuthMessage('Password reset email sent. Please check your inbox.'));
    } catch (e) {
      emit(AuthError(_cleanError(e.toString())));
    }
    // We should revert back to unauthenticated so the form reappears
    // instead of staying loading or forever message
    emit(AuthUnauthenticated());
  }

  Future<void> signOut() async {
    try {
      await _repository.signOut();
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(_cleanError(e.toString())));
    }
  }

  String _cleanError(String msg) {
    if (msg.contains('rate_limit') || msg.contains('over_email_send_rate_limit')) {
      return 'Too many attempts. Please wait a few minutes and try again.';
    }
    if (msg.contains('invalid_credentials')) return 'Invalid email or password.';
    if (msg.contains('user_already_exists')) {
      return 'An account with this email already exists.';
    }
    if (msg.contains('weak_password')) {
      return 'Password must be at least 6 characters.';
    }
    if (msg.contains('email_not_confirmed')) {
      return 'Please check your email to confirm your account.';
    }
    if (msg.contains('network') || msg.contains('SocketException')) {
      return 'No internet connection. Please check your network.';
    }
    return msg.replaceAll('Exception: ', '').replaceAll('AuthException: ', '');
  }

  @override
  Future<void> close() {
    _authSub?.cancel();
    return super.close();
  }
}
