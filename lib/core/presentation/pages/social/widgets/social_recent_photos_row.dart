import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/services/permission_helper.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'dart:math' as math;

/// Recent photos gallery row widget
class SocialRecentPhotosRow extends StatefulWidget {
  const SocialRecentPhotosRow({
    super.key,
    required this.onPhotoTap,
    this.maxPhotos = 10,
  });

  final ValueChanged<File> onPhotoTap;
  final int maxPhotos;

  @override
  State<SocialRecentPhotosRow> createState() => _SocialRecentPhotosRowState();
}

class _SocialRecentPhotosRowState extends State<SocialRecentPhotosRow> {
  List<AssetEntity> _recentPhotos = [];
  bool _isLoading = true;
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    _loadRecentPhotos();
  }

  Future<void> _loadRecentPhotos() async {
    try {
      // Check photos permission (no request - use PermissionHelper)
      if (!mounted) return;
      final hasPhotos = await PermissionHelper.instance.checkPhotosForFeature(
        context,
        featureName: 'recent photos',
      );
      if (!hasPhotos) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _hasPermission = false;
          });
        }
        return;
      }

      if (mounted) setState(() => _hasPermission = true);

      final List<AssetPathEntity> albums = await PhotoManager.getAssetPathList(
        type: RequestType.image,
        hasAll: true,
      );

      if (albums.isEmpty) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
        return;
      }

      final recentAlbum = albums.first;
      final photos = await recentAlbum.getAssetListRange(
        start: 0,
        end: widget.maxPhotos,
      );

      if (mounted) {
        setState(() {
          _recentPhotos = photos;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading recent photos: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _onPhotoTap(AssetEntity asset) async {
    try {
      final file = await asset.file;
      if (file != null && mounted) {
        widget.onPhotoTap(file);
      }
    } catch (e) {
      debugPrint('Error loading photo file: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return SizedBox(
        height: 80.h,
        child: Center(
          child: SizedBox(
            width: 20.w,
            height: 20.w,
            child: const ThemedLoader(useLightColor: true, strokeWidth: 2),
          ),
        ),
      );
    }

    if (!_hasPermission) return const SizedBox.shrink();

    // Ensure photosToShow is an int and capped to 3 thumbnails
    final photosToShow = _recentPhotos.isEmpty
        ? 0
        : math.min(_recentPhotos.length, 3);
    final totalItems = 1 + photosToShow; // 1 for picker + recent photos
    final size = 56.r;

    return SizedBox(
      height: 64.h,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 6.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: totalItems,
          separatorBuilder: (_, __) => SizedBox(width: 12.w),
          itemBuilder: (context, index) {
            // First item is the circular media picker
            if (index == 0) {
              return GestureDetector(
                onTap: () async {
                  try {
                    // Let AddImageBottomSheet navigate with full selection (supports multiple photos/videos)
                    await AddImageBottomSheet.show(
                      context,
                      shouldNavigate: true,
                    );
                  } catch (e) {
                    debugPrint('Error opening gallery bottom sheet: $e');
                  }
                },
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: Colors.white12,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.add_photo_alternate,
                      color: Colors.white,
                      size: 24.w,
                    ),
                  ),
                ),
              );
            }

            final asset = _recentPhotos[index - 1];
            return GestureDetector(
              onTap: () => _onPhotoTap(asset),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                    width: 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: FutureBuilder<Widget?>(
                    future: _buildThumbnail(asset),
                    builder: (context, snapshot) {
                      if (snapshot.hasData && snapshot.data != null) {
                        return snapshot.data!;
                      }
                      return Container(
                        color: const Color(0xFF2A2A2A),
                        child: Center(
                          child: Icon(
                            Icons.image,
                            color: Colors.white.withValues(alpha: 0.5),
                            size: 24.w,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<Widget?> _buildThumbnail(AssetEntity asset) async {
    try {
      final thumbnail = await asset.thumbnailDataWithSize(
        const ThumbnailSize(200, 200),
      );
      if (thumbnail != null) {
        final size = 64.r;
        return Image.memory(
          thumbnail,
          width: size,
          height: size,
          fit: BoxFit.cover,
        );
      }
    } catch (e) {
      debugPrint('Error building thumbnail: $e');
    }
    return null;
  }
}
