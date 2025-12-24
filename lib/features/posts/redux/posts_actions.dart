import 'package:equatable/equatable.dart';
import '../models/post.dart';

/// Base class for all posts actions
abstract class PostsAction extends Equatable {
  const PostsAction();
  
  @override
  List<Object?> get props => [];
}

/// Load initial posts action
class PostsLoadAction extends PostsAction {
  const PostsLoadAction();
}

/// Search posts action
class PostsSearchAction extends PostsAction {
  final String query;
  
  const PostsSearchAction(this.query);
  
  @override
  List<Object?> get props => [query];
}

/// Load more posts action (pagination)
class PostsLoadMoreAction extends PostsAction {
  const PostsLoadMoreAction();
}

/// Posts success action
class PostsSuccessAction extends PostsAction {
  final List<Post> posts;
  final bool hasMore;
  final String? searchQuery;
  
  const PostsSuccessAction({
    required this.posts,
    required this.hasMore,
    this.searchQuery,
  });
  
  @override
  List<Object?> get props => [posts, hasMore, searchQuery];
}

/// Posts loading action
class PostsLoadingAction extends PostsAction {
  const PostsLoadingAction();
}

/// Posts loading more action
class PostsLoadingMoreAction extends PostsAction {
  const PostsLoadingMoreAction();
}

/// Posts error action
class PostsErrorAction extends PostsAction {
  final String message;
  
  const PostsErrorAction(this.message);
  
  @override
  List<Object?> get props => [message];
}

/// Posts empty action
class PostsEmptyAction extends PostsAction {
  final String? searchQuery;
  
  const PostsEmptyAction([this.searchQuery]);
  
  @override
  List<Object?> get props => [searchQuery];
}

