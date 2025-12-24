import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:redux/redux.dart';
import 'app_state.dart';
import 'app_reducer.dart';
import 'features/auth/redux/auth_middleware.dart';
import 'features/auth/redux/auth_actions.dart';
import 'features/auth/redux/auth_state.dart';
import 'features/posts/redux/posts_middleware.dart';
import 'features/auth/ui/login_page.dart';
import 'features/posts/ui/posts_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    // Create Redux store
    final store = Store<AppState>(
      appReducer,
      initialState: AppState.initial(),
      middleware: [
        createAuthMiddleware(),
        createPostsMiddleware(),
      ],
    );
    
    // Initialize auth state
    store.dispatch(const AuthInitializeAction());
    
    return StoreProvider<AppState>(
      store: store,
      child: MaterialApp(
        title: 'Posts Demo',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

/// Wrapper widget that handles authentication routing
/// Shows login page if unauthenticated, posts page if authenticated
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});
  
  @override
  Widget build(BuildContext context) {
    return StoreConnector<AppState, AuthState>(
      converter: (store) => store.state.authState,
      builder: (context, authState) {
        if (authState.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        
        if (authState.isAuthenticated) {
          return const PostsPage();
        }
        
        // Unauthenticated
        return const LoginPage();
      },
    );
  }
}

