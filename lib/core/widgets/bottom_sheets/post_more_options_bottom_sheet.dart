import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class PostMoreOptions {
  const PostMoreOptions({
    this.allowComments = true,
    this.allowReuse = true,
    this.contentDisclosureAds = false,
    this.alternativeText,
    this.aiGeneratedContent = false,
    this.identifySimilarProducts = false,
    this.allowVisualSearch = true,
    this.saveToDevice = false,
    this.saveWithWatermark = false,
    this.audienceControls = false,
  });

  final bool allowComments;
  final bool allowReuse;
  final bool contentDisclosureAds;
  final String? alternativeText;
  final bool aiGeneratedContent;
  final bool identifySimilarProducts;
  final bool allowVisualSearch;
  final bool saveToDevice;
  final bool saveWithWatermark;
  final bool audienceControls;

  PostMoreOptions copyWith({
    bool? allowComments,
    bool? allowReuse,
    bool? contentDisclosureAds,
    String? alternativeText,
    bool? aiGeneratedContent,
    bool? identifySimilarProducts,
    bool? allowVisualSearch,
    bool? saveToDevice,
    bool? saveWithWatermark,
    bool? audienceControls,
  }) {
    return PostMoreOptions(
      allowComments: allowComments ?? this.allowComments,
      allowReuse: allowReuse ?? this.allowReuse,
      contentDisclosureAds: contentDisclosureAds ?? this.contentDisclosureAds,
      alternativeText: alternativeText ?? this.alternativeText,
      aiGeneratedContent: aiGeneratedContent ?? this.aiGeneratedContent,
      identifySimilarProducts: identifySimilarProducts ?? this.identifySimilarProducts,
      allowVisualSearch: allowVisualSearch ?? this.allowVisualSearch,
      saveToDevice: saveToDevice ?? this.saveToDevice,
      saveWithWatermark: saveWithWatermark ?? this.saveWithWatermark,
      audienceControls: audienceControls ?? this.audienceControls,
    );
  }
}

class PostMoreOptionsBottomSheet extends StatefulWidget {
  const PostMoreOptionsBottomSheet({super.key, required this.initial});

  final PostMoreOptions initial;

  static Future<PostMoreOptions?> show(
    BuildContext context, {
    PostMoreOptions initial = const PostMoreOptions(),
  }) {
    return showModalBottomSheet<PostMoreOptions>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      builder: (_) => PostMoreOptionsBottomSheet(initial: initial),
    );
  }

  @override
  State<PostMoreOptionsBottomSheet> createState() =>
      _PostMoreOptionsBottomSheetState();
}

class _PostMoreOptionsBottomSheetState extends State<PostMoreOptionsBottomSheet> {
  late PostMoreOptions _options;

  @override
  void initState() {
    super.initState();
    _options = widget.initial;
  }

  /// Dismiss without a result so [PopScope] always returns the latest [_options].
  void _dismiss() => Navigator.of(context).pop();

  @override
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && context.mounted) {
          Navigator.of(context).pop(_options);
        }
      },
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * .82,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF000000),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28.r),
            topRight: Radius.circular(28.r),
          ),
        ),
        child: Column(
          children: [

            /// Header
            _buildHeader(),

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  18.w,
                  8.h,
                  18.w,
                  MediaQuery.of(context).padding.bottom + 20.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    /// Video Settings
                    _buildVideoSettings(),

                    SizedBox(height: 12.h),

                    /// Advanced Settings
                    _buildAdvancedSettings(),

                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildHeader() {
    return Column(
      children: [
        SizedBox(height: 12.h),
        Container(
          width: 42.w,
          height: 5.h,
          decoration: BoxDecoration(
            color: const Color(0xFF3A3A3C),
            borderRadius: BorderRadius.circular(100.r),
          ),
        ),

        SizedBox(height: 18.h),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Row(
            children: [

              // const Spacer(),

              Text(
                "More options",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const Spacer(),

              InkWell(
                borderRadius: BorderRadius.circular(100.r),
                onTap: _dismiss,
                child: Container(
                  width: 34.w,
                  height: 34.w,
                  decoration: const BoxDecoration(
                    color: Color(0xFF1A1A1A),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 18.sp,
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 18.h),

        Divider(
          color: Colors.white.withOpacity(.08),
          height: 1,
        ),
      ],
    );
  }
  Widget _buildVideoSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        _buildSectionTitle("Video settings"),

        SizedBox(height: 8.h),

        _buildOptionCard(
          icon: Icons.chat_bubble_outline_rounded,
          title: "Allow comments",
          value: _options.allowComments,
          onChanged: (v) {
            setState(() {
              _options = _options.copyWith(
                allowComments: v,
              );
            });
          },
        ),

        SizedBox(height: 12.h),

        _buildOptionCard(
          icon: Icons.repeat_rounded,
          title: "Allow reuse of content",
          subtitle: "Remake, add to Story, stickers.",
          value: _options.allowReuse,
          onChanged: (v) {
            setState(() {
              _options = _options.copyWith(
                allowReuse: v,
              );
            });
          },
        ),
      ],
    );
  }
  Widget _buildAdvancedSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Advanced settings"),

        SizedBox(height: 6.h),
        _buildOptionCard(
          icon: Icons.auto_awesome_outlined,
          title: "AI-generated content",
          subtitle:
          "Add this label to tell your viewers\n"
              "that this content is generated or\n"
              "edited with AI.",
          value: _options.aiGeneratedContent,
          onChanged: (v) {
            setState(() {
              _options = _options.copyWith(
                aiGeneratedContent: v,
              );
            });
          },
        ),

        SizedBox(height: 12.h),

        _buildOptionCard(
          icon: Icons.download_outlined,
          title: "Save to device",
          subtitle:
          "Your post will be saved to your\n"
              "device unless a violation of\n"
              "community guidelines is found.",
          value: _options.saveToDevice,
          onChanged: (v) {
            setState(() {
              _options = _options.copyWith(
                saveToDevice: v,
              );
            });
          },
        ),

        SizedBox(height: 12.h),

        _buildOptionCard(
          icon: Icons.branding_watermark_outlined,
          title: "Save posts with watermark",
          subtitle:
          "This only affects photos and\n"
              "videos posted by you.",
          value: _options.saveWithWatermark,
          onChanged: (v) {
            setState(() {
              _options = _options.copyWith(
                saveWithWatermark: v,
              );
            });
          },
        ),
      ],
    );
  }
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 2.w, bottom: 12.h),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          color: const Color(0xFF8E8E93),
          fontSize: 13.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8.w,
        vertical: 12.h,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: const Color(0xFF262626),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28.w,
            height: 28.w,
            decoration: BoxDecoration(
              color: const Color(0xFF232323),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 20.sp,
            ),
          ),

          SizedBox(width: 8.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 15.sp,
                  ),
                ),
                if (subtitle != null) ...[
                  SizedBox(height: 3.h),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF8E8E93),
                      fontSize: 12.sp,
                      height: 1.45,
                    ),
                  ),
                ],
              ],
            ),
          ),

          SizedBox(width: 12.w),

          Transform.scale(
            scale: .90,
            child: CupertinoSwitch(
              value: value,
              onChanged: onChanged,
              activeTrackColor: const Color(0xFF34C759),
              inactiveTrackColor: const Color(0xFF3A3A3C),
              thumbColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
