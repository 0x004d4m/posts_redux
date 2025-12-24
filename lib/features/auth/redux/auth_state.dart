import 'package:equatable/equatable.dart';
import '../models/user.dart';

/// Authentication state
class AuthState extends Equatable {
  final bool isLoading;
  final bool isAuthenticated;
  final User? user;
  final String? error;
  
  const AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.user,
    this.error,
  });
  
  /// Initial state
  factory AuthState.initial() {
    return const AuthState();
  }
  
  /// Loading state
  factory AuthState.loading() {
    return const AuthState(isLoading: true);
  }
  
  /// Authenticated state
  factory AuthState.authenticated(User user) {
    return AuthState(
      isAuthenticated: true,
      user: user,
    );
  }
  
  /// Unauthenticated state
  factory AuthState.unauthenticated() {
    return const AuthState(isAuthenticated: false);
  }
  
  /// Error state
  factory AuthState.error(String message) {
    return AuthState(error: message);
  }
  
  /// Copy with method
  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    User? user,
    String? error,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      error: error,
    );
  }
  
  @override
  List<Object?> get props => [isLoading, isAuthenticated, user, error];
}

