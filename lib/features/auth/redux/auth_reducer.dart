import '../redux/auth_state.dart';
import '../redux/auth_actions.dart';

/// Auth reducer - handles state changes based on actions
AuthState authReducer(AuthState state, dynamic action) {
  if (action is AuthLoadingAction) {
    return state.copyWith(isLoading: true, error: null);
  }
  
  if (action is AuthSuccessAction) {
    return AuthState.authenticated(action.user);
  }
  
  if (action is AuthErrorAction) {
    return state.copyWith(
      isLoading: false,
      error: action.message,
      isAuthenticated: false,
    );
  }
  
  if (action is AuthUnauthenticatedAction) {
    return AuthState.unauthenticated();
  }
  
  return state;
}

