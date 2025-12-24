import '../redux/posts_state.dart';
import '../redux/posts_actions.dart';

/// Posts reducer - handles state changes based on actions
PostsState postsReducer(PostsState state, dynamic action) {
  if (action is PostsLoadingAction) {
    return state.copyWith(isLoading: true, error: null);
  }
  
  if (action is PostsLoadingMoreAction) {
    return state.copyWith(isLoadingMore: true);
  }
  
  if (action is PostsSuccessAction) {
    return PostsState.success(
      posts: action.posts,
      hasMore: action.hasMore,
      searchQuery: action.searchQuery,
    );
  }
  
  if (action is PostsErrorAction) {
    return state.copyWith(
      isLoading: false,
      isLoadingMore: false,
      error: action.message,
    );
  }
  
  if (action is PostsEmptyAction) {
    return PostsState.empty(action.searchQuery);
  }
  
  return state;
}

