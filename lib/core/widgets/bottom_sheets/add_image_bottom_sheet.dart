import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mr_amani_customer_app/core/services/permission_helper.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';

/// Image selection data model
class SelectedImage {
  const SelectedImage({required this.id, required this.path});

  final String id;
  final String path;
}

/// Video selection data model
class SelectedVideo {
  const SelectedVideo({
    required this.id,
    required this.path,
    this.skipCompositedTextOverlay = false,
  });

  final String id;
  final String path;

  /// True when the clip already has on-screen text baked in (e.g. edited elsewhere).
  /// Skips duplicate Flutter preview layers and FFmpeg overlay on upload.
  final bool skipCompositedTextOverlay;

  /// Skip drawing/compositing app text when the file is already burned in-app
  /// ([path] contains `video_overlay_`) or [skipCompositedTextOverlay] is set.
  bool get shouldSkipAppTextOverlay =>
      path.contains('video_overlay_') || skipCompositedTextOverlay;
}

/// Media type enum
enum MediaType { image, video }

class AddImageBottomSheet extends StatefulWidget {
  const AddImageBottomSheet({
    super.key,
    this.shouldNavigate = true,
    this.parentRouter,
  });

  final bool shouldNavigate;
  final GoRouter? parentRouter;

  static Future<dynamic> show(
    BuildContext context, {
    bool shouldNavigate = true,
  }) {
    // Capture the parent's router before showing the bottom sheet
    final GoRouter? parentRouter = shouldNavigate ? GoRouter.of(context) : null;

    return showModalBottomSheet<dynamic>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useRootNavigator: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      builder: (_) => AddImageBottomSheet(
        shouldNavigate: shouldNavigate,
        parentRouter: parentRouter,
      ),
    );
  }

  @override
  State<AddImageBottomSheet> createState() {
    return _AddImageBottomSheetState();
  }
}

class _AddImageBottomSheetState extends State<AddImageBottomSheet>
    with WidgetsBindingObserver {
  final Set<String> _selectedImageIds = {};
  final Set<String> _selectedVideoIds = {};
  final ImagePicker _imagePicker = ImagePicker();

  // Validation limits
  static const int _maxMedia = 5;
  static const int _maxVideoDurationSeconds = 300;
  static const int _maxFileSizeBytes = 100 * 1024 * 1024; // 100 MB

  // Data
  List<AssetEntity> _galleryMedia = [];
  bool _isLoading = true;
  bool _hasPermission = false;
  int _nextMediaId = 1000;

  // Captured media
  final List<({String id, String path, MediaType type})> _capturedMedia = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadGalleryMedia();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      if (!_hasPermission) _loadGalleryMedia();
    }
  }

  /// 1. PERMISSION & LOADING LOGIC
  Future<void> _loadGalleryMedia() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      // Check photos permission (no request - use PermissionHelper)
      final hasPhotos = await PermissionHelper.instance.checkPhotosForFeature(
        context,
        featureName: 'selecting photos',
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
        type: RequestType.common,
        hasAll: true,
        filterOption: FilterOptionGroup(
          imageOption: const FilterOption(
            sizeConstraint: SizeConstraint(ignoreSize: true),
          ),
          videoOption: const FilterOption(
            sizeConstraint: SizeConstraint(ignoreSize: true),
          ),
          orders: [
            const OrderOption(type: OrderOptionType.createDate, asc: false),
          ],
        ),
      );

      if (albums.isNotEmpty) {
        final AssetPathEntity recentAlbum = albums.first;
        final int totalCount = await recentAlbum.assetCountAsync;
        final int loadCount = totalCount > 80 ? 80 : totalCount;

        final List<AssetEntity> media = await recentAlbum.getAssetListRange(
          start: 0,
          end: loadCount,
        );

        if (mounted) {
          setState(() {
            _galleryMedia = media;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _galleryMedia = [];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      debugPrint("Error loading gallery: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasPermission = false;
        });
        AppSnackbar.showError('Unable to load gallery.');
      }
    }
  }

  int get _totalSelectedCount =>
      _selectedImageIds.length + _selectedVideoIds.length;

  /// 2. SAFE FILE VALIDATION
  Future<void> _validateAssetInBackground(
    AssetEntity asset, {
    required bool isVideo,
  }) async {
    try {
      File? file = await asset.file;
      file ??= await asset.originFile.timeout(
        const Duration(seconds: 3),
        onTimeout: () => null,
      );

      if (file == null) {
        if (mounted) {
          _removeSelection(asset.id, isVideo);
          AppSnackbar.showError('Unable to access file.');
        }
        return;
      }

      if (await file.length() > _maxFileSizeBytes && mounted) {
        _removeSelection(asset.id, isVideo);
        AppSnackbar.showError('File size exceeds 100MB.');
      }
    } catch (e) {
      if (mounted) _removeSelection(asset.id, isVideo);
    }
  }

  void _removeSelection(String id, bool isVideo) {
    setState(() {
      isVideo ? _selectedVideoIds.remove(id) : _selectedImageIds.remove(id);
    });
  }

  Future<void> _toggleMediaSelection(AssetEntity asset) async {
    final String assetId = asset.id;
    final isVideo = asset.type == AssetType.video;

    if (isVideo) {
      if (_selectedVideoIds.contains(assetId)) {
        setState(() => _selectedVideoIds.remove(assetId));
        return;
      }
    } else {
      if (_selectedImageIds.contains(assetId)) {
        setState(() => _selectedImageIds.remove(assetId));
        return;
      }
    }

    if (_totalSelectedCount >= _maxMedia) {
      AppSnackbar.showError('Maximum $_maxMedia media items allowed.');
      return;
    }

    if (isVideo && asset.duration > _maxVideoDurationSeconds) {
      AppSnackbar.showError('Video exceeds 5 minutes.');
      return;
    }

    setState(() {
      isVideo ? _selectedVideoIds.add(assetId) : _selectedImageIds.add(assetId);
    });
    _validateAssetInBackground(asset, isVideo: isVideo);
  }

  void _toggleCapturedMediaSelection(String id, MediaType type) {
    final isVideo = type == MediaType.video;
    if (isVideo) {
      if (_selectedVideoIds.contains(id)) {
        setState(() => _selectedVideoIds.remove(id));
        return;
      }
    } else {
      if (_selectedImageIds.contains(id)) {
        setState(() => _selectedImageIds.remove(id));
        return;
      }
    }

    if (_totalSelectedCount >= _maxMedia) {
      AppSnackbar.showError('Maximum $_maxMedia media items allowed.');
      return;
    }

    setState(() {
      isVideo ? _selectedVideoIds.add(id) : _selectedImageIds.add(id);
    });
  }

  Future<void> _pickImagesFromGallery() async {
    if (_totalSelectedCount >= _maxMedia) {
      AppSnackbar.showError('Maximum $_maxMedia media items allowed.');
      return;
    }
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage(
        imageQuality: 85,
      );
      if (images.isNotEmpty && mounted) {
        int addedCount = 0;
        for (final image in images) {
          if (_totalSelectedCount + addedCount >= _maxMedia) break;
          final file = File(image.path);
          if (await file.length() > _maxFileSizeBytes) continue;

          final imageId = 'picked_${_nextMediaId++}';
          _capturedMedia.insert(0, (
            id: imageId,
            path: image.path,
            type: MediaType.image,
          ));
          _selectedImageIds.add(imageId);
          addedCount++;
        }
        setState(() {});
      }
    } catch (e) {
      debugPrint('Error picking images: $e');
    }
  }

  Future<void> _pickVideoFromGallery() async {
    if (_totalSelectedCount >= _maxMedia) {
      AppSnackbar.showError('Maximum $_maxMedia media items allowed.');
      return;
    }
    try {
      // Use pickMultipleMedia for multiple video selection (works better than pickVideo on some devices)
      final List<XFile> medias = await _imagePicker.pickMultipleMedia(
        limit: _maxMedia - _totalSelectedCount,
      );
      if (medias.isNotEmpty && mounted) {
        int addedCount = 0;
        for (final xfile in medias) {
          if (_totalSelectedCount + addedCount >= _maxMedia) break;
          final path = xfile.path;
          final lower = path.toLowerCase();
          final isVideo =
              lower.endsWith('.mp4') ||
              lower.endsWith('.mov') ||
              lower.endsWith('.avi') ||
              lower.endsWith('.mkv') ||
              lower.endsWith('.webm') ||
              (xfile.mimeType?.startsWith('video/') ?? false);
          if (!isVideo) continue;

          final file = File(path);
          if (await file.length() > _maxFileSizeBytes) continue;

          final videoId = 'picked_${_nextMediaId++}';
          _capturedMedia.insert(0, (
            id: videoId,
            path: path,
            type: MediaType.video,
          ));
          _selectedVideoIds.add(videoId);
          addedCount++;
        }
        setState(() {});
      }
    } catch (e) {
      debugPrint('Error picking video: $e');
      if (mounted) {
        AppSnackbar.showError(
          'Unable to pick video. Try selecting from the gallery below.',
        );
      }
    }
  }

  /// 3. FIXED NAVIGATION LOGIC
  Future<void> _onNext() async {
    if (_selectedImageIds.isEmpty && _selectedVideoIds.isEmpty) {
      AppSnackbar.showError('Please select at least one image or video.');
      return;
    }

    final List<SelectedImage> selectedImages = [];
    final List<SelectedVideo> selectedVideos = [];

    // Process Gallery
    for (final asset in _galleryMedia) {
      final bool isImageSelected =
          asset.type == AssetType.image && _selectedImageIds.contains(asset.id);
      final bool isVideoSelected =
          asset.type == AssetType.video && _selectedVideoIds.contains(asset.id);

      if (isImageSelected || isVideoSelected) {
        File? file;
        try {
          // 1. Try Cached File
          file = await asset.file;
          // 2. Try Origin File with LONGER timeout (5 seconds)
          // Video files can be large/slow to retrieve on Scoped Storage
          file ??= await asset.originFile.timeout(
            const Duration(seconds: 5),
            onTimeout: () => null,
          );
        } catch (e) {
          debugPrint("Error retrieving file for asset ${asset.id}: $e");
        }

        if (file != null) {
          if (asset.type == AssetType.video) {
            selectedVideos.add(SelectedVideo(id: asset.id, path: file.path));
          } else {
            // Default to image for other types
            selectedImages.add(SelectedImage(id: asset.id, path: file.path));
          }
        } else {
          // Optional: Show error if a file couldn't be retrieved
          debugPrint("Could not retrieve file for selected asset: ${asset.id}");
        }
      }
    }

    // Process Captured
    for (final media in _capturedMedia) {
      if (media.type == MediaType.image &&
          _selectedImageIds.contains(media.id)) {
        selectedImages.add(SelectedImage(id: media.id, path: media.path));
      } else if (media.type == MediaType.video &&
          _selectedVideoIds.contains(media.id)) {
        selectedVideos.add(SelectedVideo(id: media.id, path: media.path));
      }
    }

    if (!mounted) return;

    // Safety check: If file retrieval failed entirely, don't navigate to broken screen
    if (selectedImages.isEmpty && selectedVideos.isEmpty) {
      AppSnackbar.showError(
        'Unable to process selected media. Please try again.',
      );
      return;
    }

    debugPrint('=== _onNext DEBUG ===');
    debugPrint('shouldNavigate: ${widget.shouldNavigate}');
    debugPrint('parentRouter: ${widget.parentRouter}');
    debugPrint('selectedImages: ${selectedImages.length}');
    debugPrint('selectedVideos: ${selectedVideos.length}');
    //
    // if (widget.shouldNavigate && widget.parentRouter != null) {
    //   debugPrint('Attempting navigation to socialPostPreviewSelect...');
    //
    //   // Close bottom sheet first
    //   Navigator.of(context, rootNavigator: true).pop();
    //
    //   // Navigate to preview screen first (Your Story | Next), then Next goes to create post
    //   try {
    //     widget.parentRouter!.pushNamed(
    //       'socialPostPreviewSelect',
    //       extra: <String, dynamic>{
    //         'images': selectedImages,
    //         'videos': selectedVideos,
    //       },
    //     );
    //     debugPrint('Navigation called successfully');
    //   } catch (e) {
    //     debugPrint('Navigation error: $e');
    //   }
    // } else {
    //   debugPrint('Returning data via pop (shouldNavigate=false or no router)');
    //   Navigator.of(context).pop(<String, dynamic>{
    //     'images': selectedImages,
    //     'videos': selectedVideos,
    //   });
    // }
    if (widget.shouldNavigate && widget.parentRouter != null) {
      debugPrint('Attempting navigation to socialCreatePost...');

      // Close bottom sheet first
      Navigator.of(context, rootNavigator: true).pop();

      try {
        widget.parentRouter!.pushNamed(
          'socialCreatePost', // ✅ Direct navigation (preview removed)
          extra: <String, dynamic>{
            'images': selectedImages,
            'videos': selectedVideos,
          },
        );
        debugPrint('Navigation to socialCreatePost successful');
      } catch (e) {
        debugPrint('Navigation error: $e');
      }
    } else {
      debugPrint('Returning data via pop (shouldNavigate=false or no router)');
      Navigator.of(context).pop(<String, dynamic>{
        'images': selectedImages,
        'videos': selectedVideos,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasSelectedMedia =
        _selectedImageIds.isNotEmpty || _selectedVideoIds.isNotEmpty;
    final totalItems = _capturedMedia.length + _galleryMedia.length;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      child: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _HeaderSection(
              onClose: () => Navigator.of(context).pop(),
              onPickImages: _pickImagesFromGallery,
              onPickVideo: _pickVideoFromGallery,
            ),
            SizedBox(height: 10.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 23.w),
              child: Row(
                children: [
                  Text(
                    'Select Media',
                    style: GoogleFonts.poppins(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      height: 24 / 16,
                    ),
                  ),
                  const Spacer(),
                  if (hasSelectedMedia)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        '$_totalSelectedCount/$_maxMedia selected',
                        style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 10.h),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 320.h),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 19.5.w),
                child: _buildMediaContent(totalItems),
              ),
            ),
            SizedBox(height: 20.h),
            Container(
              height: 69.h,
              color: const Color(0xFF2B2B2B),
              child: Center(
                child: GestureDetector(
                  onTap: hasSelectedMedia ? _onNext : null,
                  child: Container(
                    width: 129.w,
                    height: 44.h,
                    decoration: BoxDecoration(
                      gradient: hasSelectedMedia
                          ? const LinearGradient(
                              colors: [Color(0xFF51A2FF), Color(0xFFAD46FF)],
                            )
                          : null,
                      color: hasSelectedMedia
                          ? null
                          : Colors.grey.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Center(
                      child: Text(
                        'Next',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaContent(int totalItems) {
    if (_isLoading) {
      return Center(child: ThemedLoader(strokeWidth: 2.w));
    }

    if (!_hasPermission) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_library_outlined,
              size: 48.w,
              color: Colors.white54,
            ),
            SizedBox(height: 12.h),
            Text(
              'Gallery access required',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: Colors.white70,
              ),
            ),
            SizedBox(height: 8.h),
            GestureDetector(
              onTap: () async {
                if (Platform.isAndroid)
                  await openAppSettings();
                else
                  await PhotoManager.openSetting();
                if (mounted) _loadGalleryMedia();
              },
              child: Text(
                'Open Settings',
                style: GoogleFonts.poppins(
                  fontSize: 13.sp,
                  color: const Color(0xFFFF467E),
                  decoration: TextDecoration.underline,
                  decorationColor: const Color(0xFFFF467E),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const BouncingScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 8.w,
        crossAxisSpacing: 8.w,
        childAspectRatio: 1.0,
      ),
      itemCount: totalItems,
      itemBuilder: (context, index) {
        if (index < _capturedMedia.length) {
          final media = _capturedMedia[index];
          final isSelected = media.type == MediaType.image
              ? _selectedImageIds.contains(media.id)
              : _selectedVideoIds.contains(media.id);
          return _CapturedMediaThumbnail(
            key: ValueKey('${media.id}_$isSelected'),
            mediaPath: media.path,
            isSelected: isSelected,
            isVideo: media.type == MediaType.video,
            onTap: () => _toggleCapturedMediaSelection(media.id, media.type),
          );
        }

        final galleryIndex = index - _capturedMedia.length;
        final asset = _galleryMedia[galleryIndex];
        final isSelected = asset.type == AssetType.video
            ? _selectedVideoIds.contains(asset.id)
            : _selectedImageIds.contains(asset.id);
        return _GalleryMediaThumbnail(
          key: ValueKey('${asset.id}_$isSelected'),
          asset: asset,
          isSelected: isSelected,
          onTap: () => _toggleMediaSelection(asset),
        );
      },
    );
  }
}

class AddMoreTile extends StatelessWidget {
  const AddMoreTile({super.key, required this.isLimited, required this.onTap});

  final bool isLimited;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2B2B2B),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.1),
            width: 1.w,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: const Color(0xFFFF467E).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isLimited ? Icons.settings_backup_restore : Icons.add_a_photo,
                color: const Color(0xFFFF467E),
                size: 24.w,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              isLimited ? 'Manage' : 'Camera',
              style: GoogleFonts.poppins(
                fontSize: 10.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({
    required this.onClose,
    required this.onPickImages,
    required this.onPickVideo,
  });
  final VoidCallback onClose;
  final VoidCallback onPickImages;
  final VoidCallback onPickVideo;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60.h,
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF696969).withValues(alpha: 0.3),
            offset: Offset(0, 1.h),
            blurRadius: 0,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 23.w),
        child: Row(
          children: [
            Text(
              'Add Media',
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: onPickImages,
              child: Icon(Icons.photo_library, color: Colors.white, size: 24.w),
            ),
            SizedBox(width: 14.w),
            GestureDetector(
              onTap: onPickVideo,
              child: Icon(Icons.video_library, color: Colors.white, size: 24.w),
            ),
            SizedBox(width: 14.w),
            GestureDetector(
              onTap: onClose,
              child: SvgPicture.asset(
                'assets/icons/social/add_image_close.svg',
                width: 24.w,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GalleryMediaThumbnail extends StatelessWidget {
  const _GalleryMediaThumbnail({
    super.key,
    required this.asset,
    required this.isSelected,
    required this.onTap,
  });
  final AssetEntity asset;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isVideo = asset.type == AssetType.video;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          border: isSelected
              ? Border.all(color: const Color(0xFFFF467E), width: 2.w)
              : null,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(isSelected ? 10.r : 12.r),
              child: FutureBuilder<Uint8List?>(
                future: asset.thumbnailDataWithSize(
                  const ThumbnailSize(200, 200),
                  quality: 80,
                ),
                builder: (context, snapshot) {
                  if (snapshot.data != null)
                    return Image.memory(snapshot.data!, fit: BoxFit.cover);
                  return Container(color: Colors.grey[800]);
                },
              ),
            ),
            if (isSelected)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              ),
            if (isVideo)
              Positioned(
                bottom: 4.h,
                right: 4.w,
                child: Icon(Icons.play_arrow, size: 12.w, color: Colors.white),
              ),
            if (isSelected)
              Positioned(
                right: 4.w,
                top: 4.h,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF467E),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check, color: Colors.white, size: 14.w),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CapturedMediaThumbnail extends StatelessWidget {
  const _CapturedMediaThumbnail({
    super.key,
    required this.mediaPath,
    required this.isSelected,
    required this.isVideo,
    required this.onTap,
  });
  final String mediaPath;
  final bool isSelected;
  final bool isVideo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          border: isSelected
              ? Border.all(color: const Color(0xFFFF467E), width: 2.w)
              : null,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(isSelected ? 10.r : 12.r),
              child: isVideo
                  ? Container(
                      color: Colors.black,
                      child: const Center(
                        child: Icon(Icons.videocam, color: Colors.white70),
                      ),
                    )
                  : Image.file(
                      File(mediaPath),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Container(color: Colors.grey[800]),
                    ),
            ),
            if (isSelected)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              ),
            if (!isSelected)
              Positioned(
                left: 4.w,
                top: 4.h,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Text(
                    'ADD',
                    style: GoogleFonts.poppins(
                      fontSize: 8.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            if (isVideo)
              Positioned(
                bottom: 4.h,
                right: 4.w,
                child: Icon(Icons.play_arrow, size: 12.w, color: Colors.white),
              ),
            if (isSelected)
              Positioned(
                right: 4.w,
                top: 4.h,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF467E),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check, color: Colors.white, size: 14.w),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
