import 'app_state.dart';
import 'features/auth/redux/auth_reducer.dart';
import 'features/posts/redux/posts_reducer.dart';

/// Root reducer - combines all feature reducers
AppState appReducer(AppState state, dynamic action) {
  return AppState(
    authState: authReducer(state.authState, action),
    postsState: postsReducer(state.postsState, action),
  );
}

