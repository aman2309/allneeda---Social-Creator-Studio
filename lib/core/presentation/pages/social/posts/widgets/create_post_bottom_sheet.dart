import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

class CreatePostBottomSheet extends StatelessWidget {
  const CreatePostBottomSheet({
    super.key,
    required this.captionController,
    required this.hashtagController,
    required this.isPosting,
    required this.onPost,
    required this.onClose,
    this.onSaveDraft,
    this.onUpdateDraft,
    this.isSaving = false,
    this.isEditMode = false,
    this.isDraftEditMode = false,
    this.hideTitle = false,
  });

  final TextEditingController captionController;
  final TextEditingController hashtagController;
  final bool isPosting;
  final VoidCallback onPost;
  final VoidCallback onClose;
  final VoidCallback? onSaveDraft;
  final bool isSaving;
  final bool isEditMode;
  final bool isDraftEditMode;
  final VoidCallback? onUpdateDraft;

  /// When true, title is not shown (e.g. when used inside scroll with title above).
  final bool hideTitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 406.h,
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10.r),
          topRight: Radius.circular(10.r),
        ),
      ),
      child: Stack(
        children: [
          Column(
            children: [
              // Content
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!hideTitle) ...[
                        Container(
                          margin: EdgeInsets.only(top: 28.h),
                          width: double.infinity,
                          child: Text(
                            isDraftEditMode
                                ? 'Draft Post'
                                : (isEditMode ? 'Update Post' : 'Create Post'),
                            style: GoogleFonts.poppins(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(height: 30.h),
                      ] else ...[
                        SizedBox(height: 16.h),
                      ],
                      // Caption input
                      Container(
                        height: 132.h,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: TextField(
                          controller: captionController,
                          maxLines: null,
                          style: GoogleFonts.poppins(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFFA4A4A4),
                            height: 24 / 16,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Add Caption',
                            hintStyle: GoogleFonts.poppins(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFFA4A4A4),
                              height: 24 / 16,
                            ),
                            border: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      // Hashtag input
                      Container(
                        height: 48.h,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: hashtagController,
                                style: GoogleFonts.poppins(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF4FC3F7),
                                  height: 24 / 16,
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
                                  final cleanValue = value.replaceAll('#', '');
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
                                  String formatted = formattedParts.join(', ');

                                  // If ends with separator, add ", #" for next hashtag
                                  if (endsWithSeparator &&
                                      formattedParts.isNotEmpty) {
                                    formatted = '$formatted, #';
                                  } else if (value.isNotEmpty &&
                                      formattedParts.isEmpty) {
                                    formatted = '#';
                                  }

                                  if (formatted != value) {
                                    hashtagController.value = TextEditingValue(
                                      text: formatted,
                                      selection: TextSelection.collapsed(
                                        offset: formatted.length,
                                      ),
                                    );
                                  }
                                },
                                decoration: InputDecoration(
                                  hintText: '#AddHashtag',
                                  hintStyle: GoogleFonts.poppins(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w400,
                                    color: const Color(0xFFA4A4A4),
                                    height: 24 / 16,
                                  ),
                                  border: InputBorder.none,
                                  errorBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                            SizedBox(width: 52.w),
                            // Hashtag icon
                            SvgPicture.asset(
                              'assets/icons/social/hashtag_icon.svg',
                              width: 24.w,
                              height: 24.h,
                              colorFilter: const ColorFilter.mode(
                                Color(0xFF4FC3F7),
                                BlendMode.srcIn,
                              ),
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(
                                    Icons.tag,
                                    color: const Color(0xFF4FC3F7),
                                    size: 24.w,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 30.h),
                      // Buttons row
                      Row(
                        children: [
                          // Save Draft button (only show in create mode, not when editing draft)
                          if (!isEditMode &&
                              !isDraftEditMode &&
                              onSaveDraft != null)
                            Expanded(
                              child: GestureDetector(
                                onTap: (isPosting || isSaving)
                                    ? null
                                    : onSaveDraft,
                                child: Container(
                                  height: 48.h,
                                  decoration: BoxDecoration(
                                    color: (isPosting || isSaving)
                                        ? const Color(0xFF555555)
                                        : const Color(0xFF2A2A2A),
                                    borderRadius: BorderRadius.circular(14.r),
                                    border: Border.all(
                                      color: const Color(0xFF4FC3F7),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Center(
                                    child: isSaving
                                        ? SizedBox(
                                            width: 22.w,
                                            height: 22.w,
                                            child:
                                                const ThemedLoader(
                                                  color: Color(0xFF4FC3F7),
                                                  strokeWidth: 2.5,
                                                ),
                                          )
                                        : Text(
                                            'Save Draft',
                                            style: GoogleFonts.poppins(
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF4FC3F7),
                                              height: 16 / 20,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          if (!isEditMode &&
                              !isDraftEditMode &&
                              onSaveDraft != null)
                            SizedBox(width: 12.w),
                          // Update Draft button (only when editing a draft)
                          if (isDraftEditMode && onUpdateDraft != null)
                            Expanded(
                              child: GestureDetector(
                                onTap: (isPosting || isSaving)
                                    ? null
                                    : onUpdateDraft,
                                child: Container(
                                  height: 48.h,
                                  decoration: BoxDecoration(
                                    color: (isPosting || isSaving)
                                        ? const Color(0xFF555555)
                                        : const Color(0xFF2A2A2A),
                                    borderRadius: BorderRadius.circular(14.r),
                                    border: Border.all(
                                      color: const Color(0xFF4FC3F7),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Center(
                                    child: isSaving
                                        ? SizedBox(
                                            width: 22.w,
                                            height: 22.w,
                                            child:
                                                const ThemedLoader(
                                                  color: Color(0xFF4FC3F7),
                                                  strokeWidth: 2.5,
                                                ),
                                          )
                                        : Text(
                                            'Update Draft',
                                            style: GoogleFonts.poppins(
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF4FC3F7),
                                              height: 16 / 20,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          if (isDraftEditMode && onUpdateDraft != null)
                            SizedBox(width: 12.w),
                          // Post button (always available)
                          Expanded(
                            child: GestureDetector(
                              onTap: (isPosting || isSaving) ? null : onPost,
                              child: Container(
                                height: 48.h,
                                decoration: BoxDecoration(
                                  gradient: (isPosting || isSaving)
                                      ? const LinearGradient(
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                          colors: [
                                            Color(0xFF777777),
                                            Color(0xFF777777),
                                          ],
                                        )
                                      : const LinearGradient(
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
                                    isPosting ? 'Posting...' : 'Post',
                                    style: GoogleFonts.poppins(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      height: 16 / 20,
                                    ),
                                  ),
                                ),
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
        ],
      ),
    );
  }

  /// Helper used when we want only the caption + hashtag fields,
  /// without the buttons container and without internal horizontal
  /// padding, so that outer padding can be controlled by the caller.
  static Widget buildCaptionAndHashtagFields({
    required TextEditingController captionController,
    required TextEditingController hashtagController,
    bool hideTitle = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!hideTitle) ...[SizedBox(height: 16.h)],
        // Caption input
        Container(
          height: 132.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: TextField(
            controller: captionController,
            maxLines: null,
            style: GoogleFonts.poppins(
              fontSize: 13.sp,
              fontWeight: FontWeight.w400,
              color: const Color(0xFFA4A4A4),
              height: 24 / 16,
            ),
            decoration: InputDecoration(
              hintText: 'Add Caption',
              hintStyle: GoogleFonts.poppins(
                fontSize: 13.sp,
                fontWeight: FontWeight.w400,
                color: const Color(0xFFA4A4A4),
                height: 24 / 16,
              ),
              border: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        SizedBox(height: 16.h),
        // Hashtag input
        Container(
          height: 48.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: hashtagController,
                  style: GoogleFonts.poppins(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF4FC3F7),
                    height: 24 / 16,
                  ),
                  onChanged: (value) {
                    if (value.isEmpty) return;

                    final endsWithSeparator =
                        value.endsWith(' ') ||
                        value.endsWith(',') ||
                        value.endsWith(', ');

                    final cleanValue = value.replaceAll('#', '');
                    final parts = cleanValue.split(RegExp(r'[,\s]+'));
                    final formattedParts = <String>[];

                    for (final part in parts) {
                      final clean = part.trim();
                      if (clean.isNotEmpty) {
                        formattedParts.add('#$clean');
                      }
                    }

                    String formatted = formattedParts.join(', ');

                    if (endsWithSeparator && formattedParts.isNotEmpty) {
                      formatted = '$formatted, #';
                    } else if (value.isNotEmpty && formattedParts.isEmpty) {
                      formatted = '#';
                    }

                    if (formatted != value) {
                      hashtagController.value = TextEditingValue(
                        text: formatted,
                        selection: TextSelection.collapsed(
                          offset: formatted.length,
                        ),
                      );
                    }
                  },
                  decoration: InputDecoration(
                    hintText: '#AddHashtag',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFFA4A4A4),
                      height: 24 / 16,
                    ),
                    border: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              SizedBox(width: 52.w),
              SvgPicture.asset(
                'assets/icons/social/hashtag_icon.svg',
                width: 24.w,
                height: 24.h,
                colorFilter: const ColorFilter.mode(
                  Color(0xFF4FC3F7),
                  BlendMode.srcIn,
                ),
                errorBuilder: (context, error, stackTrace) =>
                    Icon(Icons.tag, color: const Color(0xFF4FC3F7), size: 24.w),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Helper to render only the buttons row (Save Draft / Post / Story / Close),
  /// used when caption + hashtag are placed elsewhere and only actions
  /// need to be pinned to the bottom.
  /// When [onStory] is provided, shows both Post and Story buttons (no toggle).
  /// When [isVoteMode] is true, Save Draft uses purple-to-blue gradient border.
  static Widget buildButtonsRow({
    required bool isPosting,
    required bool isSaving,
    required bool isEditMode,
    required bool isDraftEditMode,
    required VoidCallback onPost,
    required VoidCallback onClose,
    VoidCallback? onSaveDraft,
    VoidCallback? onUpdateDraft,
    VoidCallback? onStory,
    bool isVoteMode = false,
  }) {
    return Row(
      children: [
        // Save Draft button (only in create mode, not when editing draft)
        // Vote mode: purple-to-blue gradient border per Figma
        if (!isEditMode && !isDraftEditMode && onSaveDraft != null)
          Expanded(
            child: GestureDetector(
              onTap: (isPosting || isSaving) ? null : onSaveDraft,
              child: Container(
                height: 48.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14.r),
                  gradient: isVoteMode && !(isPosting || isSaving)
                      ? const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          // colors: [
                          //   Color(0xFF8A2BE2), // BlueViolet
                          //   Color(0xFF0077B6), // Blue
                          // ],
                    colors: [
                      Color(0xFF668EFF), // ✅ Blue (same as Post)
                      Color(0xFF8A2BE2), // ✅ Purple
                    ],
                        )
                      : null,
                  color: (isPosting || isSaving)
                      ? const Color(0xFF555555)
                      : (isVoteMode ? null : const Color(0xFF2A2A2A)),
                  border: !isVoteMode || (isPosting || isSaving)
                      ? Border.all(
                          color: (isPosting || isSaving)
                              ? const Color(0xFF555555)
                              // : const Color(0xFF4FC3F7),
                              : const Color(0xFF668EFF),
                          width: 1.5,
                        )
                      : null,
                ),
                child: (isVoteMode && !(isPosting || isSaving)
                    ? Container(
                        margin: const EdgeInsets.all(1.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.circular(12.5.r),
                        ),
                        child: Center(
                          child: isSaving
                              ? SizedBox(
                                  width: 22.w,
                                  height: 22.w,
                                  child: const ThemedLoader(
                                    color: const Color(0xFF668EFF), // ✅ blue

                                    // color: Color(0xFF4FC3F7),
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Text(
                                  'Save Draft',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF8A2BE2),
                                  ),
                                ),
                        ),
                      )
                    : Center(
                        child: isSaving
                            ? SizedBox(
                                width: 22.w,
                                height: 22.w,
                                child: const ThemedLoader(
                                  // color: Color(0xFF4FC3F7),
                                  color: Color(0xFF668EFF),
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Text(
                                'Save Draft',
                                style: GoogleFonts.poppins(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  // color: const Color(0xFF4FC3F7),
                                  color: const Color(0xFF668EFF),
                                ),
                              ),
                      )),
              ),
            ),
          ),
        if (!isEditMode && !isDraftEditMode && onSaveDraft != null)
          SizedBox(width: 12.w),
        // Post button (or Update when editing)
        Expanded(
          child: GestureDetector(
            // onTap: isPosting ? null : onPost,
            onTap: onPost,
            child: Container(
              height: 48.h,
              decoration: BoxDecoration(
                gradient: (isPosting || isSaving)
                    ? const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Color(0xFF555555), Color(0xFF555555)],
                      )
                    : const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        // colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                  colors: [
                    Color(0xFF668EFF), // ✅ NEW BLUE (from your image)
                    Color(0xFF8A2BE2), // ✅ PURPLE (match UI)
                  ],
                      ),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Center(
                child: Text(
                  isPosting
                      ? (isEditMode ? 'Updating...' : 'Posting...')
                      : (isEditMode
                          ? 'Update'
                          : (isDraftEditMode ? 'Update Draft' : 'Post')),
                  style: GoogleFonts.poppins(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (onStory != null && !isEditMode && !isDraftEditMode) ...[
          SizedBox(width: 12.w),
          Expanded(
            child: GestureDetector(
              onTap: isPosting ? null : onStory,
              child: Container(
                height: 48.h,
                decoration: BoxDecoration(
                  color: (isPosting || isSaving)
                      ? const Color(0xFF555555)
                      : const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: AppColors.dashboardPink.withOpacity(0.6),
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    'Story',
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        // SizedBox(width: 12.w),
        // // Close button
        // GestureDetector(
        //   onTap: onClose,
        //   child: Container(
        //     width: 48.h,
        //     height: 48.h,
        //     decoration: BoxDecoration(
        //       color: const Color(0xFF2A2A2A),
        //       borderRadius: BorderRadius.circular(14.r),
        //     ),
        //     child: Center(
        //       child: SvgPicture.asset(
        //         'assets/icons/social/add_image_close.svg',
        //         width: 24.w,
        //         height: 24.h,
        //         colorFilter: const ColorFilter.mode(
        //           Colors.white,
        //           BlendMode.srcIn,
        //         ),
        //         errorBuilder: (context, error, stackTrace) =>
        //             Icon(Icons.close, color: Colors.white, size: 24.w),
        //       ),
        //     ),
        //   ),
        // ),
      ],
    );
  }
}
