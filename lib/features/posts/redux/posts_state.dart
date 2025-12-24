import 'package:equatable/equatable.dart';
import '../models/post.dart';

/// Posts state
class PostsState extends Equatable {
  final bool isLoading;
  final bool isLoadingMore;
  final List<Post> posts;
  final bool hasMore;
  final String? error;
  final String? searchQuery;
  
  const PostsState({
    this.isLoading = false,
    this.isLoadingMore = false,
    this.posts = const [],
    this.hasMore = false,
    this.error,
    this.searchQuery,
  });
  
  /// Initial state
  factory PostsState.initial() {
    return const PostsState();
  }
  
  /// Loading state
  factory PostsState.loading() {
    return const PostsState(isLoading: true);
  }
  
  /// Success state
  factory PostsState.success({
    required List<Post> posts,
    required bool hasMore,
    String? searchQuery,
  }) {
    return PostsState(
      posts: posts,
      hasMore: hasMore,
      searchQuery: searchQuery,
    );
  }
  
  /// Empty state
  factory PostsState.empty([String? searchQuery]) {
    return PostsState(searchQuery: searchQuery);
  }
  
  /// Error state
  factory PostsState.error(String message) {
    return PostsState(error: message);
  }
  
  /// Copy with method
  PostsState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    List<Post>? posts,
    bool? hasMore,
    String? error,
    String? searchQuery,
  }) {
    return PostsState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      posts: posts ?? this.posts,
      hasMore: hasMore ?? this.hasMore,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
  
  @override
  List<Object?> get props => [isLoading, isLoadingMore, posts, hasMore, error, searchQuery];
}

