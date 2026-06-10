import 'dart:io';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image/image.dart' as img;
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/error/failures.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/models/social_create_models.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/effects_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/entities/uploaded_file.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/usecases/upload_file.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/create_reel_request_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/repositories/social_reel_repository.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/usecases/create_story.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/providers/social_create_provider.dart';
import 'package:provider/provider.dart';

/// Page for creating a post with selected effect
class SocialEffectPostPage extends StatefulWidget {
  const SocialEffectPostPage({
    super.key,
    required this.selectedEffect,
    required this.capturedImagePath,
    this.postMode,
  });

  final EffectItem selectedEffect;
  final String capturedImagePath;
  final SocialPostMode? postMode;

  @override
  State<SocialEffectPostPage> createState() => _SocialEffectPostPageState();
}

class _SocialEffectPostPageState extends State<SocialEffectPostPage> {
  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _hashtagController = TextEditingController();
  bool _isCreatingStory = false;

  @override
  void initState() {
    super.initState();
    print('=== SOCIAL EFFECT POST PAGE ===');
    print(
      'Selected effect: ${widget.selectedEffect.id} - ${widget.selectedEffect.name}',
    );
    print('Post mode: ${widget.postMode}');
    print('Captured image path: ${widget.capturedImagePath}');
    print('==============================');
  }

  static const String _dismissIconPath =
      'assets/icons/social/effect_post_dismiss.svg';
  static const String _hashtagIconPath = 'assets/icons/social/hashtag_icon.svg';
  static const String _beautyEffectOverlayPath =
      'assets/images/social/effect_beauty_new.png';
  static const String _rainyEffectOverlayPath =
      'assets/images/social/beauty_effect_overlay.png';
  static const String _puppyMainImagePath =
      'assets/images/social/puppy_main.png';

  @override
  void dispose() {
    _captionController.dispose();
    _hashtagController.dispose();
    super.dispose();
  }

  Future<void> _createStory() async {
    print('=== CREATING STORY ===');
    print('Effect ID: ${widget.selectedEffect.id}');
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
      final hashtags = _hashtagController.text.trim();

      // Combine caption and hashtags into description
      final description = [
        caption,
        hashtags,
      ].where((element) => element.isNotEmpty).join('\n');

      // Upload the image
      final String imagePathToUpload = widget.capturedImagePath;
      print('Uploading image: $imagePathToUpload');
      final uploadFileUseCase = sl<UploadFile>();
      final Either<Failure, UploadedFile> uploadResult =
          await uploadFileUseCase(imagePathToUpload);
      print('Upload result: ${uploadResult.isRight() ? 'Success' : 'Failed'}');

      await uploadResult.fold(
        (failure) async {
          final message =
              failure.message ?? 'Failed to upload image. Please try again.';
          AppSnackbar.showError(message);
          setState(() {
            _isCreatingStory = false;
          });
        },
        (uploadedFile) async {
          // Create story using the API
          final createStoryUseCase = sl<CreateStory>();
          final params = CreateStoryParams(
            title: caption.isNotEmpty ? caption : '',
            description: description.isNotEmpty ? description : '',
            image: [uploadedFile.url],
            emoji: '☀️✨',
            videoUrl: <String>[],
            coverImage: uploadedFile.url,
            status: true,
            postType: 'Image',
            caption: caption.isNotEmpty ? caption : null,
            hashtag: hashtags.isNotEmpty ? hashtags : null,
            effectImage: null,
            effectName: widget.selectedEffect.name,
            isEffectApplied: true,
            contentType: null,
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
                  if (message.isEmpty ||
                      message == 'Validation error occurred') {
                    message = 'Please check your story details and try again';
                  }
                }
              } else {
                message =
                    failure.message ??
                    'Failed to create story. Please try again.';
              }
              AppSnackbar.showError(message);
            },
            (_) {
              AppSnackbar.showSuccess('Story shared successfully');
              if (mounted) {
                // Clear all pages and go to dashboard with refresh
                // Add timestamp to force widget rebuild and ensure refresh is triggered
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
        },
      );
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
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(color: Color(0xff111111)),
            ),
          ),
          // Dark overlay
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.3)),
          ),
          // Status bar gradient overlay
          Positioned(
            top: 0,
            left: -2.w,
            right: -2.w,
            height: 45.h,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF111111),
                    const Color(0xFF111111).withOpacity(0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Stack(
              children: [
                // Dismiss button (X) - top-left
                Positioned(
                  left: 16.w,
                  top: 30.h,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: SvgPicture.asset(
                      _dismissIconPath,
                      width: 40.w,
                      height: 40.h,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                      errorBuilder: (context, error, stackTrace) =>
                          Icon(Icons.close, color: Colors.white, size: 24.w),
                    ),
                  ),
                ),
                // Captured image preview (top center)
                Positioned(
                  left: (1.sw - 190.w) / 2,
                  top: 30.h,
                  child: Container(
                    width: 190.w,
                    height: 330.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14.r),
                      child: Stack(
                        children: [
                          // Background image
                          Image.asset(
                            widget.capturedImagePath,
                            fit: BoxFit.cover,
                            width: 190.w,
                            height: 330.h,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  color: const Color(0xFF2A2A2A),
                                  width: 190.w,
                                  height: 330.h,
                                ),
                          ),
                          // Beauty effect full-screen overlay (shown when beauty effect is selected)
                          if (widget.selectedEffect.id == 'beauty')
                            Positioned.fill(
                              child: Image.asset(
                                _beautyEffectOverlayPath,
                                fit: BoxFit.cover,
                                color: Colors.white,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(color: Colors.transparent),
                              ),
                            ),
                          // Rainy effect full-screen overlay (shown when rainy effect is selected)
                          if (widget.selectedEffect.id == 'rainy')
                            Positioned.fill(
                              child: Image.asset(
                                _rainyEffectOverlayPath,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(color: Colors.transparent),
                              ),
                            ),
                          // Puppy effect centered image (shown when puppy effect is selected)
                          if (widget.selectedEffect.id == 'puppy')
                            Positioned(
                              bottom: 0.h,
                              child: Center(
                                child: Image.asset(
                                  _puppyMainImagePath,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(color: Colors.transparent),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Vote effect image (shown when vote effect is selected)
                if (widget.selectedEffect.id == 'vote')
                  Positioned(
                    left: (1.sw - 77.w) / 2,
                    top: 255.h,
                    child: Container(
                      width: 77.w,
                      height: 77.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14.r),
                        child: Image.asset(
                          'assets/images/social/effect_vote_filter.png',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(color: const Color(0xFF2A2A2A)),
                        ),
                      ),
                    ),
                  ),
                // Bottom sheet with form
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    height: 406.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E0E0E),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16.r),
                        topRight: Radius.circular(16.r),
                      ),
                    ),
                    child: Stack(
                      children: [
                        Column(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  16.w,
                                  8.h,
                                  16.w,
                                  8.h,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: 20.h),
                                    // Title
                                    Center(
                                      child: Text(
                                        'Create Post',
                                        style: GoogleFonts.poppins(
                                          fontSize: 21.sp,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white,
                                          letterSpacing: 0,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                    SizedBox(height: 28.h),
                                    // Caption input
                                    Container(
                                      height: 132.h,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2A2A2A),
                                        borderRadius: BorderRadius.circular(
                                          14.r,
                                        ),
                                      ),
                                      child: TextField(
                                        controller: _captionController,
                                        maxLines: null,
                                        expands: true,
                                        style: GoogleFonts.poppins(
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(0xFFA4A4A4),
                                          letterSpacing: 0,
                                          height: 1.5,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: 'Add Caption',
                                          hintStyle: GoogleFonts.poppins(
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.w400,
                                            color: const Color(0xFFA4A4A4),
                                            letterSpacing: 0,
                                            height: 1.5,
                                          ),
                                          contentPadding: EdgeInsets.fromLTRB(
                                            16.w,
                                            6.h,
                                            16.w,
                                            6.h,
                                          ),
                                          border: InputBorder.none,
                                          errorBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          disabledBorder: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 16.h),
                                    // Hashtag input
                                    Container(
                                      height: 48.h,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2A2A2A),
                                        borderRadius: BorderRadius.circular(
                                          14.r,
                                        ),
                                      ),
                                      child: TextField(
                                        controller: _hashtagController,
                                        style: GoogleFonts.poppins(
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(0xFF4FC3F7),
                                        ),
                                        onChanged: (value) {
                                          // Format hashtags properly
                                          if (value.isEmpty) return;

                                          // Check if ends with separator
                                          final endsWithSeparator =
                                              value.endsWith(' ') ||
                                              value.endsWith(',') ||
                                              value.endsWith(', ');

                                          // Remove all # first, then split by comma or space
                                          final cleanValue = value.replaceAll(
                                            '#',
                                            '',
                                          );
                                          final parts = cleanValue.split(
                                            RegExp(r'[,\s]+'),
                                          );
                                          final formattedParts = <String>[];

                                          for (final part in parts) {
                                            final clean = part.trim();
                                            if (clean.isNotEmpty) {
                                              formattedParts.add('#$clean');
                                            }
                                          }

                                          // Join with comma and space
                                          String formatted = formattedParts
                                              .join(', ');

                                          // If ends with separator, add ", #" for next hashtag
                                          if (endsWithSeparator &&
                                              formattedParts.isNotEmpty) {
                                            formatted = '$formatted, #';
                                          } else if (value.isNotEmpty &&
                                              formattedParts.isEmpty) {
                                            formatted = '#';
                                          }

                                          if (formatted != value) {
                                            _hashtagController
                                                .value = TextEditingValue(
                                              text: formatted,
                                              selection:
                                                  TextSelection.collapsed(
                                                    offset: formatted.length,
                                                  ),
                                            );
                                          }
                                        },
                                        decoration: InputDecoration(
                                          hintText: '#AddHashtag',
                                          hintStyle: GoogleFonts.poppins(
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.w400,
                                            color: const Color(0xFFA4A4A4),
                                          ),
                                          contentPadding: EdgeInsets.symmetric(
                                            horizontal: 16.w,
                                            vertical: 10.h,
                                          ),
                                          suffixIcon: Padding(
                                            padding: EdgeInsets.all(12.w),
                                            child: SvgPicture.asset(
                                              _hashtagIconPath,
                                              width: 20.w,
                                              height: 20.w,
                                              colorFilter:
                                                  const ColorFilter.mode(
                                                    Color(0xFF4FC3F7),
                                                    BlendMode.srcIn,
                                                  ),
                                              errorBuilder:
                                                  (
                                                    context,
                                                    error,
                                                    stackTrace,
                                                  ) => Icon(
                                                    Icons.tag,
                                                    color: const Color(
                                                      0xFF4FC3F7,
                                                    ),
                                                    size: 24.w,
                                                  ),
                                            ),
                                          ),
                                          border: InputBorder.none,
                                          errorBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          disabledBorder: InputBorder.none,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 49.h),
                                    // Post button
                                    GestureDetector(
                                      onTap: () {
                                        if (_isCreatingStory) return;
                                        // Navigate directly to create post page (Post/Story choice is on that screen)
                                        final caption = _captionController
                                            .text
                                            .trim();
                                        final hashtag = _hashtagController
                                            .text
                                            .trim();

                                        final selectedImages = [
                                          SelectedImage(
                                            id: DateTime.now()
                                                .millisecondsSinceEpoch
                                                .toString(),
                                            path: widget.capturedImagePath,
                                          ),
                                        ];

                                        final provider = context
                                            .read<SocialCreateProvider>();

                                        context.push(
                                          AppRoutes.socialCreatePost,
                                          extra: <String, dynamic>{
                                            'images': selectedImages,
                                            'video': null,
                                            'effect': widget.selectedEffect,
                                            'caption': caption.isEmpty
                                                ? null
                                                : caption,
                                            'hashtag': hashtag.isEmpty
                                                ? null
                                                : hashtag,
                                            'postMode':
                                                widget.postMode ??
                                                (widget.selectedEffect.id ==
                                                        'vote'
                                                    ? SocialPostMode.vote
                                                    : SocialPostMode.normal),
                                            'selectedSong':
                                                provider.selectedSong,
                                          },
                                        );
                                      },
                                      child: Container(
                                        width: double.infinity,
                                        height: 48.h,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16.w,
                                          vertical: 12.h,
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
                                          borderRadius: BorderRadius.circular(
                                            14.r,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            widget.selectedEffect.id == 'vote'
                                                ? 'Post Voting'
                                                : widget.selectedEffect.id ==
                                                      'puppy'
                                                ? 'Post Puppy'
                                                : widget.selectedEffect.id ==
                                                      'beauty'
                                                ? 'Post Beauty'
                                                : widget.selectedEffect.id ==
                                                      'rainy'
                                                ? 'Post Rainy'
                                                : 'Post',
                                            style: GoogleFonts.poppins(
                                              fontSize: 19.sp,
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
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
