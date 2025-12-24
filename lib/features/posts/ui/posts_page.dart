import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import '../redux/posts_actions.dart';
import '../redux/posts_state.dart';
import '../../../core/utils/debouncer.dart';
import '../../auth/redux/auth_actions.dart';
import '../../../app_state.dart';
import 'widgets/post_card.dart';
import 'widgets/loading_view.dart';
import 'widgets/error_view.dart';
import 'widgets/empty_view.dart';

/// Main posts page
/// Displays search bar, posts list, and load more button
class PostsPage extends StatefulWidget {
  const PostsPage({super.key});
  
  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _debouncer = Debouncer(delay: const Duration(milliseconds: 500));
  bool _hasLoaded = false;
  
  @override
  void initState() {
    super.initState();
  }
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Load initial posts only once
    if (!_hasLoaded) {
      _hasLoaded = true;
      StoreProvider.of<AppState>(context).dispatch(const PostsLoadAction());
    }
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    _debouncer.dispose();
    super.dispose();
  }
  
  void _onSearchChanged(String query) {
    // Debounce search to avoid too many API calls
    _debouncer.call(() {
      StoreProvider.of<AppState>(context).dispatch(PostsSearchAction(query));
    });
  }
  
  void _onLoadMore() {
    final store = StoreProvider.of<AppState>(context);
    final previousState = store.state.postsState;
    
    store.dispatch(const PostsLoadMoreAction());
    
    // Listen for state changes to detect errors
    // We'll use a simple approach: if after a delay the state hasn't changed
    // (still loading more), we can assume an error occurred
    // For now, errors during load more are handled silently
    // (posts remain, user can retry)
  }
  
  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              StoreProvider.of<AppState>(context).dispatch(const AuthLogoutAction());
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
  
  void _handleRetry() {
    final store = StoreProvider.of<AppState>(context);
    final state = store.state.postsState;
    if (state.searchQuery != null) {
      store.dispatch(PostsSearchAction(state.searchQuery!));
    } else {
      store.dispatch(const PostsLoadAction());
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search posts...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchController,
                  builder: (context, value, child) {
                    return value.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              StoreProvider.of<AppState>(context).dispatch(
                                const PostsLoadAction(),
                              );
                            },
                          )
                        : const SizedBox.shrink();
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          // Posts list
          Expanded(
            child: StoreConnector<AppState, PostsState>(
              converter: (store) => store.state.postsState,
              builder: (context, state) {
                if (state.isLoading && state.posts.isEmpty) {
                  return const LoadingView();
                }
                
                if (state.error != null && state.posts.isEmpty) {
                  return ErrorView(
                    message: state.error!,
                    onRetry: _handleRetry,
                  );
                }
                
                if (state.posts.isEmpty && !state.isLoading) {
                  return EmptyView(searchQuery: state.searchQuery);
                }
                
                return Column(
                  children: [
                    // Posts list
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () async {
                          final store = StoreProvider.of<AppState>(context);
                          if (state.searchQuery != null) {
                            store.dispatch(PostsSearchAction(state.searchQuery!));
                          } else {
                            store.dispatch(const PostsLoadAction());
                          }
                        },
                        child: ListView.builder(
                          itemCount: state.posts.length,
                          itemBuilder: (context, index) {
                            return PostCard(post: state.posts[index]);
                          },
                        ),
                      ),
                    ),
                    // Load more button
                    if (state.hasMore)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: state.isLoadingMore ? null : _onLoadMore,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: state.isLoadingMore
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : const Text('Load More'),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

