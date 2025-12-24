import 'package:equatable/equatable.dart';
import 'features/auth/redux/auth_state.dart';
import 'features/posts/redux/posts_state.dart';

/// Application state - combines all feature states
class AppState extends Equatable {
  final AuthState authState;
  final PostsState postsState;
  
  const AppState({
    required this.authState,
    required this.postsState,
  });
  
  /// Initial state
  factory AppState.initial() {
    return AppState(
      authState: AuthState.initial(),
      postsState: PostsState.initial(),
    );
  }
  
  /// Copy with method
  AppState copyWith({
    AuthState? authState,
    PostsState? postsState,
  }) {
    return AppState(
      authState: authState ?? this.authState,
      postsState: postsState ?? this.postsState,
    );
  }
  
  @override
  List<Object?> get props => [authState, postsState];
}

