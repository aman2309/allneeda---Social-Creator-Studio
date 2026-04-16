import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/app_cached_network_image.dart';
import 'package:mr_amani_customer_app/features/offline_media/data/models/offline_media_item.dart';
import 'package:mr_amani_customer_app/features/offline_media/presentation/providers/offline_media_provider.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Downloads screen - displays media saved for offline viewing.
/// Per Figma: list of items with thumbnail, title, creator, view count, duration overlay.
class SocialDownloadsPage extends StatefulWidget {
  const SocialDownloadsPage({super.key});

  @override
  State<SocialDownloadsPage> createState() => _SocialDownloadsPageState();
}

class _SocialDownloadsPageState extends State<SocialDownloadsPage> {
  static String _formatViewCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M views';
    }
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K views';
    }
    return '$count views';
  }

  static String _formatDuration(int? seconds) {
    if (seconds == null || seconds < 0) return '';
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  // @override
  // void initState() {
  //   super.initState();
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     if (mounted) {
  //       context.read<OfflineMediaProvider>().refresh();
  //     }
  //   });
  // }

  Future<bool> isOnline() async {
    var result = await Connectivity().checkConnectivity();
    return result != ConnectivityResult.none;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        final online = await isOnline();

        if (online) {
          context.read<OfflineMediaProvider>().refresh();
        } else {
          // ✅ Offline hai → API call skip
          debugPrint("Offline mode: Skipping API refresh");
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        child: Column(
          children: [
            _Header(),
            Expanded(
              child: Consumer<OfflineMediaProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading && provider.items.isEmpty) {
                    return const Center(
                      child: ThemedLoader(useLightColor: true),
                    );
                  }
                  if (provider.items.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.cloud_off_outlined,
                            size: 64.w,
                            color: Colors.white38,
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            'No downloads yet',
                            style: AppTypography.bodyLarge.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'Save videos and images for offline viewing\nfrom the more options menu on any post',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodyMedium.copyWith(
                              color: Colors.white54,
                              fontSize: 14.sp,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () => provider.refresh(),
                    color: Colors.white,
                    backgroundColor: const Color(0xFF353536),
                    child: ListView.separated(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 16.h,
                      ),
                      itemCount: provider.items.length,
                      separatorBuilder: (_, __) => SizedBox(height: 12.h),
                      itemBuilder: (context, index) {
                        final item = provider.items[index];
                        return _DownloadItemCard(
                          item: item,
                          onTap: () => context.push(
                            AppRoutes.socialOfflineMediaViewer,
                            extra: item,
                          ),
                          onMoreTap: () => _showItemOptions(
                            context,
                            item,
                            provider,
                          ),
                          formatViewCount: _formatViewCount,
                          formatDuration: _formatDuration,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showItemOptions(
    BuildContext context,
    OfflineMediaItem item,
    OfflineMediaProvider provider,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _DownloadItemOptionsSheet(
        item: item,
        onDelete: () async {
          Navigator.of(ctx).pop();
          await provider.removeFromOffline(item.id);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Removed from downloads'),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {

  Future<bool> isOnline() async {
    var result = await Connectivity().checkConnectivity();
    return result != ConnectivityResult.none;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: const BoxDecoration(
                color: Color(0xFF353536),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back_ios_new,
                size: 18.w,
                color: Colors.white,
              ),
            ),
          ),
          Expanded(
            child: Text(
              'Downloads',
              textAlign: TextAlign.center,
              style: AppTypography.bodyLarge.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 18.sp,
              ),
            ),
          ),
          SizedBox(width: 40.w),
        ],
      ),
    );
  }
}

class _DownloadItemCard extends StatelessWidget {
  const _DownloadItemCard({
    required this.item,
    required this.onTap,
    required this.onMoreTap,
    required this.formatViewCount,
    required this.formatDuration,
  });

  final OfflineMediaItem item;
  final VoidCallback onTap;
  final VoidCallback onMoreTap;
  final String Function(int) formatViewCount;
  final String Function(int?) formatDuration;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: const Color(0xFF353536),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: SizedBox(
                width: 96.w,
                height: 96.w,
                child: _Thumbnail(item: item),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title.isNotEmpty
                        ? item.title
                        : 'Post by ${item.creatorName}',
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    item.creatorName,
                    style: AppTypography.bodySmall.copyWith(
                      color: Colors.white70,
                      fontSize: 12.sp,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    formatViewCount(item.viewCount),
                    style: AppTypography.bodySmall.copyWith(
                      color: Colors.white54,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: onMoreTap,
              child: Padding(
                padding: EdgeInsets.all(4.w),
                child: Icon(
                  Icons.more_vert,
                  size: 24.w,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.item});

  final OfflineMediaItem item;

  @override
  Widget build(BuildContext context) {
    final hasDuration = item.mediaType == OfflineMediaType.video &&
        (item.durationSeconds != null && item.durationSeconds! > 0);
    final isVideo = item.mediaType == OfflineMediaType.video;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (isVideo)
          _buildVideoThumbnail()
        else
          _buildImageThumbnail(),
        if (isVideo)
          Center(
            child: Icon(
              Icons.play_circle_filled,
              color: Colors.white.withOpacity(0.9),
              size: 36.w,
            ),
          ),
        if (hasDuration)
          Positioned(
            right: 4.w,
            bottom: 4.h,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: Text(
                _formatDuration(item.durationSeconds),
                style: AppTypography.bodySmall.copyWith(
                  color: Colors.white,
                  fontSize: 10.sp,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildVideoThumbnail() {
    if (item.thumbnailUrl.isNotEmpty) {
      return AppCachedNetworkImage(
        imageUrl: item.thumbnailUrl,
        fit: BoxFit.cover,
      );
    }
    return Container(
      color: const Color(0xFF2A2A2A),
      child: Icon(
        Icons.videocam_outlined,
        color: Colors.white54,
        size: 40.w,
      ),
    );
  }

  Widget _buildImageThumbnail() {
    final localFile = File(item.localPath);
    if (localFile.existsSync()) {
      return Image.file(localFile, fit: BoxFit.cover);
    }
    if (item.thumbnailUrl.isNotEmpty) {
      return AppCachedNetworkImage(
        imageUrl: item.thumbnailUrl,
        fit: BoxFit.cover,
      );
    }
    return Container(
      color: const Color(0xFF2A2A2A),
      child: Icon(
        Icons.image_outlined,
        color: Colors.white38,
        size: 32.w,
      ),
    );
  }

  static String _formatDuration(int? seconds) {
    if (seconds == null || seconds < 0) return '00:00';
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

/// Bottom sheet for delete from downloads - per Figma design.
class _DownloadItemOptionsSheet extends StatelessWidget {
  const _DownloadItemOptionsSheet({
    required this.item,
    required this.onDelete,
  });

  final OfflineMediaItem item;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.only(top: 6.5.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFF9B9B9B),
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
            GestureDetector(
              onTap: onDelete,
              child: Container(
                margin: EdgeInsets.all(16.w),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF353536),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline,
                      size: 24.w,
                      color: Colors.red,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Delete from downloads',
                            style: AppTypography.bodyMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 16.sp,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'This will remove the media from your device. You can save it again when online.',
                            style: AppTypography.bodySmall.copyWith(
                              color: Colors.white70,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
