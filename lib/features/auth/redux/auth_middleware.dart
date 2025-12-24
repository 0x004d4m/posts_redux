import 'package:redux/redux.dart';
import '../../../core/storage/token_storage.dart';
import '../../../core/network/dio_client.dart';
import '../../../app_state.dart';
import '../redux/auth_actions.dart';
import '../redux/auth_state.dart';
import '../services/auth_api_service.dart';

/// Auth middleware - handles async operations
Middleware<AppState> createAuthMiddleware() {
  final authApiService = AuthApiService();
  final tokenStorage = TokenStorage();
  
  return (Store<AppState> store, dynamic action, NextDispatcher next) {
    // Pass action to reducer first
    next(action);
    
    // Handle async operations
    if (action is AuthInitializeAction) {
      _handleInitialize(store, tokenStorage);
    } else if (action is AuthRegisterAction) {
      _handleRegister(store, action, authApiService, tokenStorage);
    } else if (action is AuthLoginAction) {
      _handleLogin(store, action, authApiService, tokenStorage);
    } else if (action is AuthLogoutAction) {
      _handleLogout(store, authApiService, tokenStorage);
    }
  };
}

/// Update Dio client with authentication token
void _updateDioToken(String? token) {
  final dio = DioClient.instance.dio;
  if (token != null) {
    dio.options.headers['Authorization'] = 'Bearer $token';
  } else {
    dio.options.headers.remove('Authorization');
  }
}

/// Handle auth initialization
Future<void> _handleInitialize(
  Store<AppState> store,
  TokenStorage tokenStorage,
) async {
  store.dispatch(const AuthLoadingAction());
  
  final token = await tokenStorage.getToken();
  final user = await tokenStorage.getUser();
  
  if (token != null && token.isNotEmpty && user != null) {
    // Restore authentication state
    _updateDioToken(token);
    store.dispatch(AuthSuccessAction(user: user, token: token));
  } else {
    // Clear any partial data
    if (token != null) await tokenStorage.deleteToken();
    store.dispatch(const AuthUnauthenticatedAction());
  }
}

/// Handle register
Future<void> _handleRegister(
  Store<AppState> store,
  AuthRegisterAction action,
  AuthApiService authApiService,
  TokenStorage tokenStorage,
) async {
  store.dispatch(const AuthLoadingAction());
  
  try {
    final authResponse = await authApiService.register(
      firstName: action.firstName,
      lastName: action.lastName,
      email: action.email,
      password: action.password,
      passwordConfirmation: action.passwordConfirmation,
    );
    
    // Save token and user data
    await tokenStorage.saveToken(authResponse.token);
    await tokenStorage.saveUser(authResponse.user);
    
    // Update Dio client with token
    _updateDioToken(authResponse.token);
    
    store.dispatch(AuthSuccessAction(
      user: authResponse.user,
      token: authResponse.token,
    ));
  } catch (e) {
    final errorMessage = e.toString().replaceAll('Exception: ', '');
    store.dispatch(AuthErrorAction(errorMessage));
  }
}

/// Handle login
Future<void> _handleLogin(
  Store<AppState> store,
  AuthLoginAction action,
  AuthApiService authApiService,
  TokenStorage tokenStorage,
) async {
  store.dispatch(const AuthLoadingAction());
  
  try {
    final authResponse = await authApiService.login(
      email: action.email,
      password: action.password,
    );
    
    // Save token and user data
    await tokenStorage.saveToken(authResponse.token);
    await tokenStorage.saveUser(authResponse.user);
    
    // Update Dio client with token
    _updateDioToken(authResponse.token);
    
    store.dispatch(AuthSuccessAction(
      user: authResponse.user,
      token: authResponse.token,
    ));
  } catch (e) {
    final errorMessage = e.toString().replaceAll('Exception: ', '');
    store.dispatch(AuthErrorAction(errorMessage));
  }
}

/// Handle logout
Future<void> _handleLogout(
  Store<AppState> store,
  AuthApiService authApiService,
  TokenStorage tokenStorage,
) async {
  store.dispatch(const AuthLoadingAction());
  
  try {
    await authApiService.logout();
  } catch (e) {
    // Even if logout fails on server, clear local token
  } finally {
    // Clear token from storage
    await tokenStorage.deleteToken();
    
    // Remove token from Dio client
    _updateDioToken(null);
    
    store.dispatch(const AuthUnauthenticatedAction());
  }
}

