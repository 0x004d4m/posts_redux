import 'package:equatable/equatable.dart';
import '../models/user.dart';

/// Base class for all auth actions
abstract class AuthAction extends Equatable {
  const AuthAction();
  
  @override
  List<Object?> get props => [];
}

/// Initialize auth state with stored token
class AuthInitializeAction extends AuthAction {
  const AuthInitializeAction();
}

/// Register action
class AuthRegisterAction extends AuthAction {
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String passwordConfirmation;
  
  const AuthRegisterAction({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
  });
  
  @override
  List<Object?> get props => [firstName, lastName, email, password, passwordConfirmation];
}

/// Login action
class AuthLoginAction extends AuthAction {
  final String email;
  final String password;
  
  const AuthLoginAction({
    required this.email,
    required this.password,
  });
  
  @override
  List<Object?> get props => [email, password];
}

/// Logout action
class AuthLogoutAction extends AuthAction {
  const AuthLogoutAction();
}

/// Auth success action (dispatched after successful login/register)
class AuthSuccessAction extends AuthAction {
  final User user;
  final String token;
  
  const AuthSuccessAction({
    required this.user,
    required this.token,
  });
  
  @override
  List<Object?> get props => [user, token];
}

/// Auth error action
class AuthErrorAction extends AuthAction {
  final String message;
  
  const AuthErrorAction(this.message);
  
  @override
  List<Object?> get props => [message];
}

/// Auth loading action
class AuthLoadingAction extends AuthAction {
  const AuthLoadingAction();
}

/// Auth unauthenticated action
class AuthUnauthenticatedAction extends AuthAction {
  const AuthUnauthenticatedAction();
}

