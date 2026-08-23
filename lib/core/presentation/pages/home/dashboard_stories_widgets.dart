part of 'dashboard_page.dart';

class _StoriesBar extends StatelessWidget {
  const _StoriesBar({required this.stories, required this.allUserStories});

  final List<_StoryData> stories;
  final List<UserStoryGroup> allUserStories;
  // static const Color _storyBorderColor = Color(0xFFFF467E);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // height: 56.h,
      height: 96.h, // 🔥 enough space for 70 avatar + label

      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final story = stories[index];
          return _StoryAvatar(
            imagePath: story.displayImage,
            label: story.displayLabel(context),
            isOwner: story.isOwner,
            hasStories: story.hasStories,
            onTap: () {
              // Stop dashboard media playback when navigating to stories/create
              final dashboardState = context
                  .findAncestorStateOfType<_DashboardPageState>();
              dashboardState?._pauseVideos();

              if (story.userStories != null && story.userStories!.isNotEmpty) {
                // View stories (own or others)
                context.push(
                  AppRoutes.socialStoryView,
                  extra: {
                    'stories': story.userStories,
                    'initialIndex': 0,
                    'creatorName': story.creatorName,
                    'creatorImage': story.creatorImage,
                    // For own story: don't pass allUserStories so it exits when done
                    // For others: pass allUserStories to continue to next user
                    'allUserStories': story.isOwner ? null : allUserStories,
                    'initialUserIndex': story.isOwner ? 0 : index,
                  },
                );
              } else if (story.isOwner) {
                // Owner with no stories: open create page
                context.push(AppRoutes.socialCreate);
              }
            },
            onAddTap: story.isOwner
                ? () {
                    final dashboardState = context
                        .findAncestorStateOfType<_DashboardPageState>();
                    dashboardState?.pauseVideos();
                    context.push(AppRoutes.socialCreate);
                  }
                : null,
          );
        },
        separatorBuilder: (_, __) => SizedBox(width: 12.w),
        itemCount: stories.length,
      ),
    );
  }
}

class _StoryAvatar extends StatelessWidget {
  const _StoryAvatar({
    required this.imagePath,
    required this.label,
    required this.isOwner,
    this.hasStories = false,
    this.onTap,
    this.onAddTap,
  });

  final String imagePath;
  final String label;
  final bool isOwner;
  final bool hasStories;
  final VoidCallback? onTap;
  final VoidCallback? onAddTap;

  Widget _buildImage() {
    if (imagePath.isEmpty) {
      return _buildUserIconPlaceholder();
    }

    final isNetworkImage =
        imagePath.startsWith('http://') || imagePath.startsWith('https://');

    if (isNetworkImage) {
      return AppCachedNetworkImage(imageUrl: imagePath, fit: BoxFit.cover);
    } else {
      return Image.asset(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildUserIconPlaceholder();
        },
      );
    }
  }

  Widget _buildUserIconPlaceholder() {
    return Container(
      color: Colors.grey[300],
      child: Icon(Icons.person, color: Colors.grey[600], size: 32.w),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double size = 70.w; // 🔥 Increased size (Instagram feel)

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              /// 🔥 OUTER BORDER (Story Ring)
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: hasStories
                      ? const LinearGradient(
                          colors: [
                            Color(0xFF51A2FF), // blue
                            Color(0xFFAD46FF), // purple
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  border: !hasStories
                      ? Border.all(color: Colors.grey.shade400, width: 2)
                      : null,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(3), // 🔥 gap like Instagram
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    padding: const EdgeInsets.all(2),
                    child: ClipOval(child: _buildImage()),
                  ),
                ),
              ),

              /// ➕ ADD BUTTON (Owner only)
              if (isOwner)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: onAddTap,
                    child: Container(
                      width: 22.w,
                      height: 22.w,
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Icon(Icons.add, size: 14.w, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 4.h),
          SizedBox(
            width: 76.w,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
