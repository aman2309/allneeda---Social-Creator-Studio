import 'dart:io';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image/image.dart' as img;
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/error/failures.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/models/social_create_models.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/effects_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/entities/uploaded_file.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/usecases/upload_file.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/create_reel_request_model.dart' as reel;
import 'package:mr_amani_customer_app/features/social_reels/domain/repositories/social_reel_repository.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/usecases/create_story.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_song_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Page for creating a post with AR effect
class SocialArEffectPostPage extends StatefulWidget {
  const SocialArEffectPostPage({
    super.key,
    this.selectedEffect,
    this.imagePath,
    this.videoPath,
    this.postMode = SocialPostMode.normal,
    this.voteState,
    this.selectedSong,
  });

  final EffectItem? selectedEffect;
  final String? imagePath;
  final String? videoPath;
  final SocialPostMode postMode;
  final VoteState? voteState;
  final Song? selectedSong;

  @override
  State<SocialArEffectPostPage> createState() => _SocialArEffectPostPageState();
}
  String? _selectedLocation;

class _SocialArEffectPostPageState extends State<SocialArEffectPostPage> {
  final TextEditingController _captionController = TextEditingController();
  bool _isCreatingStory = false;
  VideoPlayerController? _previewVideoController;

  static const String _dismissIconPath =
      'assets/icons/social/effect_post_dismiss.svg';
  static const String _arEffectHolographicPath =
      'assets/images/social/ar_effect_holographic.png';
  static const String _locationMapCardPath =
      'assets/images/social/location_map_card.png';
  static const String _arEffectCarPath =
      'assets/images/social/ar_effect_car.png';
  @override
  void initState() {
    super.initState();
    if (widget.videoPath != null && widget.videoPath!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _initPreviewVideo());
    }
  }

  @override
  void dispose() {
    _previewVideoController?.dispose();
    _previewVideoController = null;
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _initPreviewVideo() async {
    final path = widget.videoPath;
    if (path == null || path.isEmpty) return;
    _previewVideoController?.dispose();
    final isNetwork = path.startsWith('http');
    final controller = isNetwork
        ? VideoPlayerController.networkUrl(Uri.parse(path))
        : VideoPlayerController.file(File(path));
    _previewVideoController = controller;
    if (mounted) setState(() {});
    try {
      await controller.initialize();
      if (mounted && _previewVideoController == controller) {
        setState(() {});
        controller.setLooping(true);
        controller.play();
      } else {
        controller.dispose();
      }
    } catch (_) {
      if (mounted && _previewVideoController == controller) {
        _previewVideoController = null;
        setState(() {});
      } else {
        controller.dispose();
      }
    }
  }

  /// Build widget to display the actual captured AR media (full image/video, no crop)
  Widget _buildCapturedMedia({required double width, required double height}) {
    // Priority: Image > Video > Fallback static image
    if (widget.imagePath != null && widget.imagePath!.isNotEmpty) {
      // Show full captured image (BoxFit.contain so nothing is cut off)
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: Image.file(
            File(widget.imagePath!),
            width: width,
            height: height,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) =>
                _buildFallbackImage(width, height),
          ),
        ),
      );
    } else if (widget.videoPath != null && widget.videoPath!.isNotEmpty) {
      // Show video preview when controller is ready
      final isReady =
          _previewVideoController != null &&
          _previewVideoController!.value.isInitialized;
      if (isReady) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Center(
              child: AspectRatio(
                aspectRatio: _previewVideoController!.value.aspectRatio,
                child: VideoPlayer(_previewVideoController!),
              ),
            ),
          ),
        );
      }
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Center(
          child: SizedBox(
            width: 32.w,
            height: 32.w,
            child: ThemedLoader(
              color: Colors.white54,
              strokeWidth: 2,
            ),
          ),
        ),
      );
    } else {
      return _buildFallbackImage(width, height);
    }
  }

  /// Build fallback static image
  Widget _buildFallbackImage(double width, double height) {
    return Image.asset(
      _arEffectCarPath,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Image.asset(
        _arEffectHolographicPath,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: width,
          height: height,
          color: const Color(0xFF2A2A2A),
        ),
      ),
    );
  }

  Future<void> _createStory() async {
    if (_isCreatingStory) return;

    // Frontend validation: Check if caption is empty
    final trimmedCaption = _captionController.text.trim();
    if (trimmedCaption.isEmpty) {
      AppSnackbar.showError('Please add a title to your story');
      return;
    }

    setState(() {
      _isCreatingStory = true;
    });

    try {
      final caption = trimmedCaption;
      final uploadFileUseCase = sl<UploadFile>();
      final createStoryUseCase = sl<CreateStory>();

      String? coverImageUrl;
      List<String> imageUrls = [];
      List<String> videoUrls = [];
      String postType = 'Image';

      if (widget.imagePath != null && widget.imagePath!.isNotEmpty) {
        final String imagePath = widget.imagePath!;

        // Upload image to get URL (API expects URLs, not local paths)
        final uploadResult = await uploadFileUseCase(imagePath);
        await uploadResult.fold(
          (failure) async {
            AppSnackbar.showError(
              failure.message ?? 'Failed to upload image. Please try again.',
            );
            setState(() => _isCreatingStory = false);
          },
          (UploadedFile uploadedFile) async {
            imageUrls.add(uploadedFile.url);
            coverImageUrl = uploadedFile.url;
          },
        );
        if (!mounted || imageUrls.isEmpty) return;
      } else if (widget.videoPath != null && widget.videoPath!.isNotEmpty) {
        final videoPath = widget.videoPath!;
        final uploadResult = await uploadFileUseCase(videoPath);
        await uploadResult.fold(
          (failure) async {
            AppSnackbar.showError(
              failure.message ?? 'Failed to upload video. Please try again.',
            );
            setState(() => _isCreatingStory = false);
          },
          (UploadedFile uploadedFile) async {
            videoUrls.add(uploadedFile.url);
            coverImageUrl = uploadedFile.url;
            postType = 'Video';
          },
        );
        if (!mounted || videoUrls.isEmpty) return;
      }

      final params = CreateStoryParams(
        title: caption.isNotEmpty ? caption : '',
        description: caption.isNotEmpty ? caption : '',
        image: imageUrls,
        emoji: '☀️✨',
        videoUrl: videoUrls,
        coverImage: coverImageUrl ?? '',
        status: true,
        postType: postType,
        caption: caption.isNotEmpty ? caption : null,
        effectName: widget.selectedEffect?.name,
        isEffectApplied: widget.selectedEffect != null,
      );

      final Either<Failure, Unit> createResult = await createStoryUseCase(
        params,
      );

      createResult.fold(
        (failure) {
          String message;
          if (failure is ValidationFailure) {
            // Handle validation errors with user-friendly messages
            final validationFailure = failure;
            if (validationFailure.hasFieldError('title')) {
              message = 'Please add a title to your story';
            } else if (validationFailure.hasFieldError('description')) {
              message = 'Please add a description to your story';
            } else {
              // Use the first validation error message or fallback
              message = validationFailure.getAllMessages();
              if (message.isEmpty || message == 'Validation error occurred') {
                message = 'Please check your story details and try again';
              }
            }
          } else {
            message =
                failure.message ?? 'Failed to create story. Please try again.';
          }
          AppSnackbar.showError(message);
        },
        (_) {
          AppSnackbar.showSuccess('Story shared successfully');
          if (mounted) {
            final timestamp = DateTime.now().millisecondsSinceEpoch;
            context.go(
              '${AppRoutes.socialNavigation}?refresh=true&t=$timestamp',
            );
          }
        },
      );

      if (mounted) {
        setState(() {
          _isCreatingStory = false;
        });
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError('Something went wrong. Please try again.');
        setState(() {
          _isCreatingStory = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: Column(
        children: [
          Expanded(
            child: SafeArea(
              child: Column(
                children: [
                  // Top section with dismiss button and title
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 0),
                    child: Row(
                      children: [
                        // Dismiss button (X) - top-left
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 41.w,
                            height: 41.h,
                            decoration: const BoxDecoration(
                              color: Colors.transparent,
                            ),
                            child: SvgPicture.asset(
                              _dismissIconPath,
                              width: 41.w,
                              height: 41.h,
                              colorFilter: const ColorFilter.mode(
                                Colors.white,
                                BlendMode.srcIn,
                              ),
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 24.w,
                                  ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            widget.selectedEffect != null
                                ? 'Create ${widget.selectedEffect!.name}'
                                : 'Create Post',
                            style: GoogleFonts.inter(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              letterSpacing: 0,
                              height: 0.8,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(width: 41.w), // Balance for centering
                      ],
                    ),
                  ),
                  SizedBox(height: 24.h),
                  // Show actual captured AR media - use full available space
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final w = constraints.maxWidth;
                        final h = constraints.maxHeight;
                        return Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Center(
                            child: _buildCapturedMedia(width: w, height: h),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 8.h),
                  // Bottom sheet with form
                  Container(
                    height: 260.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF111111),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16.r),
                        topRight: Radius.circular(16.r),
                      ),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 8.h),
                                // Caption input
                                Container(
                                  height: 100.h,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2A2A2A),
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                  child: TextField(
                                    controller: _captionController,
                                    maxLines: null,
                                    expands: true,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFFA4A4A4),
                                      letterSpacing: 0,
                                      height: 1.4,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'Add Caption',
                                      hintStyle: GoogleFonts.poppins(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w400,
                                        color: const Color(0xFFA4A4A4),
                                        letterSpacing: 0,
                                        height: 1.4,
                                      ),
                                      contentPadding: EdgeInsets.fromLTRB(
                                        12.w,
                                        4.h,
                                        12.w,
                                        4.h,
                                      ),
                                      border: InputBorder.none,
                                      errorBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      disabledBorder: InputBorder.none,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 35.h),
                                // Post / Story button
                                GestureDetector(
                                  onTap: () {
                                    if (_isCreatingStory) return;
                                    // Navigate directly to create post page (Post/Story choice is on that screen)
                                    final caption = _captionController.text
                                        .trim();

                                    if (widget.imagePath != null &&
                                        widget.imagePath!.isNotEmpty) {
                                      final selectedImages =
                                          <SelectedImage>[
                                            SelectedImage(
                                              id: DateTime.now()
                                                  .millisecondsSinceEpoch
                                                  .toString(),
                                              path: widget.imagePath!,
                                            ),
                                          ];

                                      context.push(
                                        AppRoutes.socialCreatePost,
                                        extra: <String, dynamic>{
                                          'images': selectedImages,
                                          'videos': <SelectedVideo>[],
                                          'effect': widget.selectedEffect,
                                          'location': _selectedLocation,
                                          'caption': caption.isEmpty
                                              ? null
                                              : caption,
                                          'postMode': widget.postMode,
                                          'voteState': widget.voteState,
                                          'selectedSong':
                                              widget.selectedSong,
                                        },
                                      );
                                    } else if (widget.videoPath != null &&
                                        widget.videoPath!.isNotEmpty) {
                                      final selectedVideo = SelectedVideo(
                                        id: DateTime.now()
                                            .millisecondsSinceEpoch
                                            .toString(),
                                        path: widget.videoPath!,
                                      );

                                      context.push(
                                        AppRoutes.socialCreatePost,
                                        extra: <String, dynamic>{
                                          'images': <SelectedImage>[],
                                          'videos': [selectedVideo],
                                          'effect': widget.selectedEffect,
                                          'location': _selectedLocation,
                                          'caption': caption.isEmpty
                                              ? null
                                              : caption,
                                          'postMode': widget.postMode,
                                          'voteState': widget.voteState,
                                          'selectedSong':
                                              widget.selectedSong,
                                        },
                                      );
                                    } else {
                                      AppSnackbar.showError(
                                        'No media captured',
                                      );
                                    }
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    height: 44.h,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 10.h,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                        colors: [
                                          Color(0xFFFF467E),
                                          Color(0xFFFF9557),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    child: Center(
                                      child: Text(
                                        widget.postMode == SocialPostMode.vote
                                            ? 'Post Voting'
                                            : 'Post',
                                        style: GoogleFonts.poppins(
                                          fontSize: 17.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                          letterSpacing: 0,
                                          height: 0.8,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Bottom indicator
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
