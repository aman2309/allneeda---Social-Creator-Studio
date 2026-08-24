import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/template_api/template_controller.dart';
import 'package:mr_amani_customer_app/core/template_api/template_model.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart'
    show SelectedImage, SelectedVideo;
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/effects_bottom_sheet.dart'
    show EffectItem;
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_song_bottom_sheet.dart'
    show Song;
import 'package:mr_amani_customer_app/custom_gallery_screen.dart';

/// Templates view - shown when Templates mode is selected
class SocialTemplatesView extends StatefulWidget {
  const SocialTemplatesView({
    super.key,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.onClose,
  });

  final int selectedCategory;
  final ValueChanged<int> onCategoryChanged;
  final VoidCallback onClose;

  static const List<String> _templateCategories = ['Audio', 'Image', 'Video'];

  @override
  State<SocialTemplatesView> createState() => _SocialTemplatesViewState();
}

class _SocialTemplatesViewState extends State<SocialTemplatesView> {
  late final TemplateController controller;

  int selectedIndex = 0;
  @override
  void initState() {
    super.initState();
    controller = context.read<TemplateController>();
    controller.fetchTemplates("");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        child: Column(
          children: [
            // Header with title and dismiss button
            Padding(
              padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 0),
              child: SizedBox(
                height: 40.h,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: widget.onClose,
                        child: Container(
                          width: 42.w,
                          height: 42.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xff3A3A3A)),
                          ),
                          child: Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 22.sp,
                          ),
                        ),
                      ),
                    ),

                    Text(
                      "Choose a template",
                      style: GoogleFonts.poppins(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 8.h),
            // Category tabs
            _TemplateCategoryTabs(
              categories: SocialTemplatesView._templateCategories,
              selectedIndex: widget.selectedCategory,
              onCategoryTap: (index) {
                widget.onCategoryChanged(index);

                final selectedCategory =
                    SocialTemplatesView._templateCategories[index];

                print("🟢 TAB CLICK: $selectedCategory");

                controller.fetchTemplates(selectedCategory);
              },
            ),

            SizedBox(height: 10.h),

            Expanded(
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, _) {
                  print("🎯 BUILD CALLED: ${controller.templates.length}");

                  if (controller.isLoading) {
                    return Center(child: CircularProgressIndicator());
                  }

                  if (controller.templates.isEmpty) {
                    return Center(
                      child: Text(
                        "No Data Found",
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  }

                  return _TemplateGrid(templates: controller.templates);
                },
              ),
            ),

            Padding(
              padding: EdgeInsets.only(bottom: 3.h),
              child: Container(
                width: 124.w,
                height: 6.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Template data model
class TemplateData {
  const TemplateData({
    required this.id,
    required this.name,
    required this.clipsCount,
    required this.clipDuration,
    required this.previewImage,
    required this.videoCount,
    required this.effectName,
    required this.effectImage,
    required this.songTitle,
    required this.songAlbumArtAsset,
    required this.songAlbumOverlayAsset,
  }) : songTrackId = null;

  final String id;
  final String name;
  final int clipsCount;
  final double clipDuration; // Duration per clip in seconds
  final String previewImage;
  final String videoCount;

  // Template effect metadata
  final String effectName;
  final String effectImage;

  // Template song metadata
  final String songTitle;
  final String songAlbumArtAsset;
  final String songAlbumOverlayAsset;
  final String? songTrackId;
}

/// Category tabs for templates
class _TemplateCategoryTabs extends StatelessWidget {
  const _TemplateCategoryTabs({
    required this.categories,
    required this.selectedIndex,
    required this.onCategoryTap,
  });

  final List<String> categories;
  final int selectedIndex;
  final ValueChanged<int> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54.h,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xff2A2A2A))),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const double tabWidth = 128; // Same look as Figma

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(categories.length, (index) {
                  final selected = selectedIndex == index;

                  return InkWell(
                    onTap: () => onCategoryTap(index),
                    child: SizedBox(
                      width: tabWidth.w,
                      height: 54.h,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Center(
                              child: Text(
                                categories[index],
                                style: GoogleFonts.poppins(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? const Color(0xffFF2E93)
                                      : Colors.white70,
                                ),
                              ),
                            ),
                          ),

                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeInOut,
                            width: double.infinity,
                            height: 2.h,
                            color: selected
                                ? const Color(0xffFF2E93)
                                : Colors.transparent,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Template grid with 2 columns
// class _TemplateGrid extends StatelessWidget {
//   const _TemplateGrid({required this.templates});
//
//   final List<_TemplateData> templates;

class _TemplateGrid extends StatelessWidget {
  final List<TemplateModel> templates;

  const _TemplateGrid({required this.templates});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 21.5.w, vertical: 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left column
          Expanded(
            child: Column(
              children: [
                for (int i = 0; i < templates.length; i += 2)
                  if (i < templates.length)
                    Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: _TemplateCard(template: templates[i]),
                    ),
              ],
            ),
          ),
          SizedBox(width: 6.w),
          // Right column
          Expanded(
            child: Column(
              children: [
                for (int i = 1; i < templates.length; i += 2)
                  if (i < templates.length)
                    Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: _TemplateCard(template: templates[i]),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Individual template card
class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.template});

  // final _TemplateData template;
  final TemplateModel template;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet<void>(
          context: context,
          backgroundColor: Colors.black,
          isScrollControlled: true,
          builder: (ctx) => _TemplatePreviewBottomSheet(template: template),
        );
      },
      child: SizedBox(
        width: 170.w,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with sound icon overlay
            Stack(
              children: [
                Container(
                  width: 170.w,
                  height: 224.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: Image.network(
                      template.previewImage,
                      width: 170.w,
                      height: 224.h,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 170.w,
                        height: 224.h,
                        color: const Color(0xFF2A2A2A),
                        child: Icon(
                          Icons.photo_library,
                          color: Colors.white.withValues(alpha: 0.5),
                          size: 40.w,
                        ),
                      ),
                    ),
                  ),
                ),
                // Sound icon overlay
                Positioned(
                  right: 12.5.w,
                  top: 190.h,
                  child: SizedBox(
                    width: 20.w,
                    height: 20.h,
                    child: SvgPicture.asset(
                      'assets/icons/social/sound_icon.svg',
                      width: 20.w,
                      height: 20.h,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.volume_up,
                        color: Colors.white,
                        size: 20.w,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            // Template name with icon
            Row(
              children: [
                Icon(
                  Icons.local_fire_department,
                  color: Colors.white,
                  size: 16.w,
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    template.name,
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      height: 1.22,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            // Stats
            Text(
              '${template.videoCount} videos · ${template.clipsCount} clips',
              style: GoogleFonts.poppins(
                fontSize: 10.sp,
                fontWeight: FontWeight.w400,
                color: Colors.white,
                height: 1.22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-screen template preview
class _TemplatePreviewBottomSheet extends StatefulWidget {
  const _TemplatePreviewBottomSheet({required this.template});

  // final _TemplateData template;
  final TemplateModel template;

  @override
  State<_TemplatePreviewBottomSheet> createState() =>
      _TemplatePreviewBottomSheetState();
}

class _TemplatePreviewBottomSheetState
    extends State<_TemplatePreviewBottomSheet>
    with SingleTickerProviderStateMixin {
  // bool _isBookmarked = false;
  late AnimationController _effectController;
  late Animation<double> _effectAnimation;

  @override
  void initState() {
    super.initState();
    _effectController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _effectAnimation = CurvedAnimation(
      parent: _effectController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _effectController.dispose();
    super.dispose();
  }

  TemplateController get controller => context.read<TemplateController>();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        color: const Color(0xFF111111),
        width: 1.sw,
        height: 1.sh,
        child: Center(
          child: SizedBox(
            width: 390.w,
            height: 844.h,
            child: Stack(
              children: [
                // Template image background
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: AnimatedBuilder(
                      animation: _effectAnimation,
                      builder: (context, _) {
                        final effect = widget.template.effectName.toLowerCase();
                        final t = _effectAnimation.value;

                        // Use two preview images from assets to better showcase
                        // the transition between photos. Primary comes from the
                        // template itself; secondary is a generic template image.
                        const fallbackSecondaryImage =
                            'assets/images/social/template_2.webp';
                        final primaryImage = widget.template.previewImage;
                        final secondaryImage =
                            primaryImage == fallbackSecondaryImage
                            ? 'assets/images/social/template_3.webp'
                            : fallbackSecondaryImage;

                        // Cross-fade between the two preview images over time.
                        Widget content = Stack(
                          fit: StackFit.expand,
                          children: [
                            Opacity(
                              opacity: 1.0 - t,
                              child: Image.network(
                                primaryImage,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2A2A2A),
                                        borderRadius: BorderRadius.circular(
                                          10.r,
                                        ),
                                      ),
                                    ),
                              ),
                            ),
                            Opacity(
                              opacity: t,
                              child: Image.network(
                                secondaryImage,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2A2A2A),
                                        borderRadius: BorderRadius.circular(
                                          10.r,
                                        ),
                                      ),
                                    ),
                              ),
                            ),
                          ],
                        );

                        if (effect.contains('soft') ||
                            effect.contains('zoom')) {
                          // Soft Zoom: slow in–out zoom
                          final scale = 0.9 + 0.15 * t; // 0.9–1.05
                          content = Transform.scale(
                            scale: scale,
                            child: content,
                          );
                        } else if (effect.contains('fade')) {
                          // Fade effects: strong opacity pulsing
                          final opacity = 0.3 + 0.7 * t; // 0.3–1.0
                          content = Opacity(opacity: opacity, child: content);
                        } else if (effect.contains('fast cut')) {
                          // Fast Cut: quick horizontal pan
                          final dx = (t - 0.5) * 40; // -20..20 px
                          content = Transform.translate(
                            offset: Offset(dx, 0),
                            child: content,
                          );
                        } else if (effect.contains('burst')) {
                          // Burst Flash: small jitter + brightness flash
                          final jitter = (t - 0.5) * 0.15; // -0.075..0.075
                          final scale = 1.0 + jitter;
                          final flashOpacity = t > 0.7 ? (t - 0.7) / 0.3 : 0.0;
                          content = Stack(
                            fit: StackFit.expand,
                            children: [
                              Transform.scale(scale: scale, child: content),
                              if (flashOpacity > 0)
                                Container(
                                  color: Colors.white.withValues(
                                    alpha: 0.3 * flashOpacity,
                                  ),
                                ),
                            ],
                          );
                        } else if (effect.contains('epic')) {
                          // Epic Cuts: slight rotation + scale
                          final angle = (t - 0.5) * 0.08; // radians
                          final scale = 0.95 + 0.1 * t;
                          content = Transform.rotate(
                            angle: angle,
                            child: Transform.scale(
                              scale: scale,
                              child: content,
                            ),
                          );
                        }

                        return content;
                      },
                    ),
                  ),
                ),
                // Top gradient
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 45.h,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.r),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFF111111),
                          const Color(0xFF111111).withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
                // Close button
                Positioned(
                  left: 16.w,
                  top: 50.h,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 41.w,
                      height: 41.w,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.35),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close, color: Colors.white, size: 20.w),
                    ),
                  ),
                ),
                // Bottom gradient with content
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 220.h,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(10.r),
                        bottomRight: Radius.circular(10.r),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.8),
                        ],
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 21.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 32.h),
                          // Title row
                          Row(
                            children: [
                              Icon(
                                Icons.local_fire_department,
                                color: Colors.white,
                                size: 20.w,
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                widget.template.name,
                                style: GoogleFonts.poppins(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  height: 1.22,
                                ),
                              ),
                              const Spacer(),
                              // GestureDetector(
                              //   onTap: () {
                              //     setState(() {
                              //       _isBookmarked = !_isBookmarked;
                              //     });
                              //   },
                              //   child: Icon(
                              //     _isBookmarked
                              //         ? Icons.bookmark
                              //         : Icons.bookmark_border,
                              //     color: Colors.white,
                              //     size: 24.w,
                              //   ),
                              // ),
                              ListenableBuilder(
                                listenable: context.watch<TemplateController>(),
                                builder: (_, __) {
                                  return GestureDetector(
                                    onTap: () {
                                      controller.toggleSave(widget.template);
                                    },
                                    child: Icon(
                                      widget.template.userIds.contains(
                                            controller.currentUserId,
                                          )
                                          ? Icons.bookmark
                                          : Icons.bookmark_border,
                                      color: Colors.white,
                                      size: 24.w,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          SizedBox(height: 6.h),
                          // Stats row
                          Text(
                            '${widget.template.videoCount} videos · ${widget.template.clipsCount} clips · ${widget.template.clipDuration}s each',
                            style: GoogleFonts.poppins(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w400,
                              color: Colors.white,
                              height: 1.22,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          // Effect info
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(20.r),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.3),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.auto_awesome,
                                      size: 16.w,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      widget.template.effectName,
                                      style: GoogleFonts.poppins(
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          // Info about selection
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  color: Colors.white.withValues(alpha: 0.8),
                                  size: 16.w,
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: Text(
                                    'Select ${widget.template.clipsCount} photos to create a ${(widget.template.clipsCount * widget.template.clipDuration).toStringAsFixed(1)}s video',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.white.withValues(
                                        alpha: 0.8,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          // Primary CTA button
                          SizedBox(
                            width: double.infinity,
                            height: 48.h,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14.r),
                                gradient: const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0xFFFF467E),
                                    Color(0xFFFF9557),
                                  ],
                                ),
                              ),
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                    vertical: 12.h,
                                  ),
                                  foregroundColor: Colors.white,
                                  backgroundColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                ),
                                // onPressed: () {
                                //   Navigator.of(context).pop();
                                //   showModalBottomSheet<void>(
                                //     context: context,
                                //     backgroundColor: Colors.transparent,
                                //     isScrollControlled: true,
                                //     builder: (ctx) =>
                                //         _TemplateMediaPickerBottomSheet(
                                //       template: widget.template,
                                //     ),
                                //   );
                                // },
                                onPressed: () async {
                                  final controller = context
                                      .read<TemplateController>();

                                  /// 🔥 API CALL
                                  await controller.useTemplate(
                                    widget.template.templateId,
                                  );

                                  Navigator.of(context).pop();

                                  showModalBottomSheet<void>(
                                    context: context,
                                    backgroundColor: Colors.transparent,
                                    isScrollControlled: true,
                                    builder: (ctx) =>
                                        _TemplateMediaPickerBottomSheet(
                                          template: widget.template,
                                        ),
                                  );
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.photo_library_outlined,
                                      color: Colors.white,
                                      size: 24.w,
                                    ),
                                    SizedBox(width: 10.w),
                                    Text(
                                      'Select ${widget.template.clipsCount} Photos',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Media picker bottom sheet with real device images
class _TemplateMediaPickerBottomSheet extends StatefulWidget {
  const _TemplateMediaPickerBottomSheet({required this.template});

  // final _TemplateData template;
  final TemplateModel template;

  @override
  State<_TemplateMediaPickerBottomSheet> createState() =>
      _TemplateMediaPickerBottomSheetState();
}

class _TemplateMediaPickerBottomSheetState
    extends State<_TemplateMediaPickerBottomSheet> {
  final List<XFile> _selectedImages = [];

  // Future<void> _pickImages() async {
  //   try {
  //     final List<XFile> previousImages =
  //         List<XFile>.from(_selectedImages);
  //
  //     final List<XFile> images = await _imagePicker.pickMultiImage(
  //       imageQuality: 80,
  //       limit: widget.template.clipsCount,
  //     );
  //
  //     if (mounted) {
  //       setState(() {
  //         if (images.isEmpty) {
  //           _selectedImages.clear();
  //           _selectedImages.addAll(previousImages);
  //         } else {
  //           _selectedImages.clear();
  //           _selectedImages.addAll(
  //             images.take(widget.template.clipsCount),
  //           );
  //         }
  //       });
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('Error picking images: $e'),
  //           backgroundColor: Colors.red,
  //         ),
  //       );
  //     }
  //   }
  // }

  // Future<void> _pickImages() async {
  //   try {
  //     final List<XFile> newImages = await _imagePicker.pickMultiImage(
  //       imageQuality: 80,
  //     );
  //
  //     if (!mounted || newImages.isEmpty) return;
  //
  //     setState(() {
  //       for (var img in newImages) {
  //         final alreadyExists = _selectedImages.any(
  //               (e) => e.path == img.path,
  //         );
  //
  //         if (alreadyExists) {
  //           /// 🔥 TOGGLE OFF (deselect)
  //           _selectedImages.removeWhere((e) => e.path == img.path);
  //         } else {
  //           /// 🔥 ADD WITH LIMIT (Instagram logic)
  //           if (_selectedImages.length >= widget.template.clipsCount) {
  //             _selectedImages.removeAt(0); // remove first (FIFO)
  //           }
  //           _selectedImages.add(img);
  //         }
  //       }
  //     });
  //   } catch (e) {
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('Error picking images: $e'),
  //           backgroundColor: Colors.red,
  //         ),
  //       );
  //     }
  //   }
  // }

  // Future<void> _pickImages() async {
  //   try {
  //     print("📸 OPEN GALLERY");
  //
  //     final List<XFile> picked = await _imagePicker.pickMultiImage(
  //       imageQuality: 80,
  //     );
  //
  //     if (!mounted) return;
  //
  //     if (picked.isEmpty) {
  //       print("⚠️ No new images picked → keep old selection");
  //       return; // 🔥 KEEP OLD SELECTION (IMPORTANT)
  //     }
  //
  //     setState(() {
  //       for (var img in picked) {
  //         final exists =
  //         _selectedImages.any((e) => e.path == img.path);
  //
  //         if (exists) {
  //           print("❌ REMOVE: ${img.path}");
  //           _selectedImages.removeWhere((e) => e.path == img.path);
  //         } else {
  //           if (_selectedImages.length >= widget.template.clipsCount) {
  //             _selectedImages.removeAt(0); // FIFO
  //           }
  //           print("✅ ADD: ${img.path}");
  //           _selectedImages.add(img);
  //         }
  //       }
  //     });
  //
  //     print("📊 FINAL COUNT: ${_selectedImages.length}");
  //   } catch (e) {
  //     print("❌ PICK ERROR: $e");
  //   }
  // }

  Future<void> _pickImages() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomGalleryScreen(
          preSelected: _selectedImages.map((e) => e.path).toList(),
          maxSelection: widget.template.clipsCount,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _selectedImages.clear();
        _selectedImages.addAll(
          (result as List<String>).map((path) => XFile(path)),
        );
      });
    }
  }

  Future<void> _createVideo() async {
    // We no longer generate a video – instead we pass the selected
    // images and template metadata directly to the create-post flow.
    if (_selectedImages.length < widget.template.clipsCount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select ${widget.template.clipsCount} images'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final router = GoRouter.of(context);

    // Preserve order of selected images
    final List<SelectedImage> images = [];
    for (int i = 0; i < _selectedImages.length; i++) {
      final image = _selectedImages[i];
      images.add(
        SelectedImage(
          id: 'template_${widget.template.templateId}_${i}_${DateTime.now().millisecondsSinceEpoch}',
          path: image.path,
        ),
      );
    }

    final EffectItem effect = EffectItem(
      id: 'template_${widget.template.templateId}',
      name: widget.template.effectName,
      imagePath: widget.template.effectImage,
    );

    final Song song = Song(
      title: widget.template.songTitle,
      albumArtPath: widget.template.songAlbumArtAsset,
      albumArtOverlayPath: widget.template.songAlbumOverlayAsset,
      trackId: widget.template.songTrackId,
    );

    // Close the picker sheet before navigating.
    // Navigator.of(context).pop();

    if (!mounted) return;
    Navigator.of(context).pop();
    router.push(
      AppRoutes.socialCreatePost,
      extra: <String, dynamic>{
        'images': images,
        'videos': <SelectedVideo>[],
        'effect': effect,
        'selectedSong': song,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final requiredCount = widget.template.clipsCount;
    final selectedCount = _selectedImages.length;
    final isComplete = selectedCount >= requiredCount;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: 14.h,
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 0.78.sh,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 30.w,
                      height: 30.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFF38383A),
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                      child: Icon(Icons.close, color: Colors.white, size: 14.w),
                    ),
                  ),
                  Text(
                    'Select Photos',
                    style: GoogleFonts.poppins(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 30.w),
                ],
              ),
              SizedBox(height: 16.h),

              // Selection info
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    Icon(
                      isComplete ? Icons.check_circle : Icons.photo_library,
                      color: isComplete
                          ? const Color(0xFF4CAF50)
                          : const Color(0xFFFF467E),
                      size: 24.w,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isComplete
                                ? 'Ready to create video!'
                                : 'Select $requiredCount photos',
                            style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '$selectedCount / $requiredCount selected · ${widget.template.clipDuration}s each',
                            style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w400,
                              color: Colors.white.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),

              // Pick images button
              GestureDetector(
                onTap: _pickImages,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFFFF467E),
                      width: 2.w,
                    ),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        color: const Color(0xFFFF467E),
                        size: 24.w,
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        _selectedImages.isEmpty
                            ? 'Open Gallery'
                            : 'Change Selection',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFFF467E),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              // // Selected images preview
              // if (_selectedImages.isNotEmpty) ...[
              //   Text(
              //     'Selected Photos (in order):',
              //     style: GoogleFonts.poppins(
              //       fontSize: 14.sp,
              //       fontWeight: FontWeight.w600,
              //       color: Colors.white,
              //     ),
              //   ),
              //   SizedBox(height: 12.h),
              //   Expanded(
              //     child: GridView.builder(
              //       padding: EdgeInsets.zero,
              //       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              //         crossAxisCount: 3,
              //         mainAxisSpacing: 10.h,
              //         crossAxisSpacing: 10.w,
              //         childAspectRatio: 1,
              //       ),
              //       itemCount: _selectedImages.length,
              //       itemBuilder: (context, index) {
              //         return Stack(
              //           children: [
              //             ClipRRect(
              //               borderRadius: BorderRadius.circular(10.r),
              //               child: Image.file(
              //                 File(_selectedImages[index].path),
              //                 fit: BoxFit.cover,
              //                 width: double.infinity,
              //                 height: double.infinity,
              //               ),
              //             ),
              //             // Deselect cross icon (top-right)
              //             Positioned(
              //               right: 6.w,
              //               top: 6.h,
              //               child: GestureDetector(
              //                 onTap: () {
              //                   setState(() {
              //                     _selectedImages.removeAt(index);
              //                   });
              //                 },
              //                 child: Container(
              //                   width: 24.w,
              //                   height: 24.w,
              //                   decoration: BoxDecoration(
              //                     color: Colors.black.withOpacity(0.6),
              //                     shape: BoxShape.circle,
              //                   ),
              //                   child: Icon(
              //                     Icons.close,
              //                     color: Colors.white,
              //                     size: 16.w,
              //                   ),
              //                 ),
              //               ),
              //             ),
              //             // Order number badge
              //             Positioned(
              //               left: 6.w,
              //               top: 6.h,
              //               child: Container(
              //                 width: 24.w,
              //                 height: 24.w,
              //                 decoration: BoxDecoration(
              //                   color: const Color(0xFFFF467E),
              //                   shape: BoxShape.circle,
              //                 ),
              //                 child: Center(
              //                   child: Text(
              //                     '${index + 1}',
              //                     style: GoogleFonts.poppins(
              //                       fontSize: 12.sp,
              //                       fontWeight: FontWeight.w600,
              //                       color: Colors.white,
              //                     ),
              //                   ),
              //                 ),
              //               ),
              //             ),
              //             // Duration badge
              //             Positioned(
              //               right: 6.w,
              //               bottom: 6.h,
              //               child: Container(
              //                 padding: EdgeInsets.symmetric(
              //                   horizontal: 6.w,
              //                   vertical: 2.h,
              //                 ),
              //                 decoration: BoxDecoration(
              //                   color: Colors.black.withOpacity(0.7),
              //                   borderRadius: BorderRadius.circular(4.r),
              //                 ),
              //                 child: Text(
              //                   '${widget.template.clipDuration}s',
              //                   style: GoogleFonts.poppins(
              //                     fontSize: 10.sp,
              //                     fontWeight: FontWeight.w500,
              //                     color: Colors.white,
              //                   ),
              //                 ),
              //               ),
              //             ),
              //           ],
              //         );
              //       },
              //     ),
              //   ),
              // ] else ...[
              //   Expanded(
              //     child: Center(
              //       child: Column(
              //         mainAxisAlignment: MainAxisAlignment.center,
              //         children: [
              //           Icon(
              //             Icons.photo_library_outlined,
              //             color: Colors.white.withOpacity(0.3),
              //             size: 64.w,
              //           ),
              //           SizedBox(height: 16.h),
              //           Text(
              //             'No photos selected',
              //             style: GoogleFonts.poppins(
              //               fontSize: 16.sp,
              //               fontWeight: FontWeight.w500,
              //               color: Colors.white.withOpacity(0.5),
              //             ),
              //           ),
              //           SizedBox(height: 8.h),
              //           Text(
              //             'Tap "Open Gallery" to select $requiredCount photos',
              //             style: GoogleFonts.poppins(
              //               fontSize: 12.sp,
              //               fontWeight: FontWeight.w400,
              //               color: Colors.white.withOpacity(0.3),
              //             ),
              //           ),
              //         ],
              //       ),
              //     ),
              //   ),
              // ],
              if (_selectedImages.isNotEmpty) ...[
                SizedBox(
                  height: 90.h,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _selectedImages.length,
                    itemBuilder: (_, index) {
                      return Padding(
                        padding: EdgeInsets.only(right: 10.w),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(
                                File(_selectedImages[index].path),
                                width: 80.w,
                                height: 80.h,
                                fit: BoxFit.cover,
                              ),
                            ),

                            /// 🔥 ORDER BADGE (Instagram style)
                            Positioned(
                              top: 4,
                              left: 4,
                              child: Container(
                                padding: EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Color(0xFFFF467E),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  "${index + 1}",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ),

                            /// ❌ REMOVE BUTTON
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedImages.removeAt(index);
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.6),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.close,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                SizedBox(height: 12.h),
              ],
              SizedBox(height: 16.h),

              // Continue button (use template with selected images)
              SizedBox(
                width: double.infinity,
                height: 52.h,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14.r),
                    gradient: isComplete
                        ? const LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                          )
                        : null,
                    color: isComplete ? null : const Color(0xFF38383A),
                  ),
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    onPressed: isComplete ? _createVideo : null,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: isComplete
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.5),
                          size: 24.w,
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          'Use Template',
                          style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: isComplete
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 8.h),
            ],
          ),
        ),
      ),
    );
  }
}

/// Note: Templates now send images directly to the create-post flow instead of
/// generating a video with FFmpeg. The video preview bottom sheet previously
/// used for the generated clip has been removed accordingly.
