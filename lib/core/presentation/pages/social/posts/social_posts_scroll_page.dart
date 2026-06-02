import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel.dart';

import 'social_single_post_page.dart';

/// Page that displays a vertical scroll of posts (like reel feed).
/// Used when opening a post from profile - allows scrolling through all user posts.
class SocialPostsScrollPage extends StatefulWidget {
  const SocialPostsScrollPage({
    super.key,
    required this.posts,
    required this.initialIndex,
  });

  final List<Reel> posts;
  final int initialIndex;

  @override
  State<SocialPostsScrollPage> createState() => _SocialPostsScrollPageState();
}

class _SocialPostsScrollPageState extends State<SocialPostsScrollPage> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.posts.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
        body: const Center(child: Text('No posts')),
      );
    }

    return Scaffold(
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        physics: const PageScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        allowImplicitScrolling: true,
        itemCount: widget.posts.length,
        itemBuilder: (context, index) {
          final post = widget.posts[index];
          final postId = post.realPostId;
          if (postId == null) {
            return const Center(child: Text('Invalid post'));
          }
          return SocialSinglePostPage(
            key: ValueKey<int>(postId),
            postId: postId,
            initialReel: post,
          );
        },
      ),
    );
  }
}
