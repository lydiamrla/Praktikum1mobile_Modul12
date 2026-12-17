import '../models/user.dart';

class AuthState {
  final User? user;
  final bool isLoading;
  final bool isChecking;
  final String? error;
  final String? message;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.isChecking = false,
    this.error,
    this.message,
  });

  bool get isLoggedIn => user != null;

  AuthState copyWith({
    User? user,
    bool clearUser = false,
    bool? isLoading,
    bool? isChecking,
    String? error,
    String? message,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      isChecking: isChecking ?? this.isChecking,
      error: error,
      message: message,
    );
  }
}