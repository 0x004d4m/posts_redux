import 'package:redux/redux.dart';
import '../../../core/config/app_config.dart';
import '../../../app_state.dart';
import '../redux/posts_actions.dart';
import '../redux/posts_state.dart';
import '../services/posts_api_service.dart';

/// Posts middleware - handles async operations
Middleware<AppState> createPostsMiddleware() {
  final postsApiService = PostsApiService();
  
  return (Store<AppState> store, dynamic action, NextDispatcher next) {
    // Pass action to reducer first
    next(action);
    
    // Handle async operations
    if (action is PostsLoadAction) {
      _handleLoad(store, postsApiService);
    } else if (action is PostsSearchAction) {
      _handleSearch(store, action, postsApiService);
    } else if (action is PostsLoadMoreAction) {
      _handleLoadMore(store, postsApiService);
    }
  };
}

/// Track current page and search query
int _currentPage = 1;
String? _currentSearchQuery;

/// Handle load initial posts
Future<void> _handleLoad(
  Store<AppState> store,
  PostsApiService postsApiService,
) async {
  store.dispatch(const PostsLoadingAction());
  _currentPage = 1;
  _currentSearchQuery = null;
  
  try {
    final response = await postsApiService.getPosts(
      page: _currentPage,
      perPage: AppConfig.defaultPerPage,
    );
    
    if (response.posts.isEmpty) {
      store.dispatch(const PostsEmptyAction());
    } else {
      store.dispatch(PostsSuccessAction(
        posts: response.posts,
        hasMore: response.hasMore,
      ));
    }
  } catch (e) {
    store.dispatch(PostsErrorAction(e.toString()));
  }
}

/// Handle search posts
Future<void> _handleSearch(
  Store<AppState> store,
  PostsSearchAction action,
  PostsApiService postsApiService,
) async {
  // If query is empty, just load normally
  if (action.query.trim().isEmpty) {
    store.dispatch(const PostsLoadAction());
    return;
  }
  
  store.dispatch(const PostsLoadingAction());
  _currentPage = 1;
  _currentSearchQuery = action.query.trim();
  
  try {
    final response = await postsApiService.getPosts(
      page: _currentPage,
      perPage: AppConfig.defaultPerPage,
      search: _currentSearchQuery,
    );
    
    if (response.posts.isEmpty) {
      store.dispatch(PostsEmptyAction(_currentSearchQuery));
    } else {
      store.dispatch(PostsSuccessAction(
        posts: response.posts,
        hasMore: response.hasMore,
        searchQuery: _currentSearchQuery,
      ));
    }
  } catch (e) {
    store.dispatch(PostsErrorAction(e.toString()));
  }
}

/// Handle load more posts
Future<void> _handleLoadMore(
  Store<AppState> store,
  PostsApiService postsApiService,
) async {
  final currentState = store.state.postsState;
  
  // Only load more if we're in success state
  if (currentState.posts.isEmpty || !currentState.hasMore) return;
  
  // Don't load if already loading more
  if (currentState.isLoadingMore) return;
  
  store.dispatch(const PostsLoadingMoreAction());
  
  try {
    _currentPage++;
    final response = await postsApiService.getPosts(
      page: _currentPage,
      perPage: AppConfig.defaultPerPage,
      search: _currentSearchQuery,
    );
    
    // Append new posts to existing list
    final updatedPosts = [...currentState.posts, ...response.posts];
    
    store.dispatch(PostsSuccessAction(
      posts: updatedPosts,
      hasMore: response.hasMore,
      searchQuery: _currentSearchQuery,
    ));
  } catch (e) {
    // On error, revert to previous state (keep existing posts)
    // The error will be shown via snackbar in the UI
    store.dispatch(PostsSuccessAction(
      posts: currentState.posts,
      hasMore: currentState.hasMore,
      searchQuery: currentState.searchQuery,
    ));
  }
}

