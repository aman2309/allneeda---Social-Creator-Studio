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
  Widget build(BuildContext context) {
    // Always return the latest toggles when the sheet closes (drag, tap outside, or X).
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && context.mounted) {
          Navigator.of(context).pop(_options);
        }
      },
      child: Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 12.h),
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 16.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  'More options',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Positioned(
                  right: 0,
                  child: GestureDetector(
                    onTap: _dismiss,
                    child: Container(
                      width: 32.w,
                      height: 32.w,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close, color: Colors.white, size: 18.w),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 16.w,
                right: 16.w,
                bottom: MediaQuery.of(context).padding.bottom + 16.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionLabel('Privacy settings'),
                  SizedBox(height: 8.h),
                  _buildCard([
                    _buildToggleItem(
                      icon: Icons.chat_bubble_outline,
                      label: 'Allow comments',
                      value: _options.allowComments,
                      onChanged: (v) => setState(
                        () => _options = _options.copyWith(allowComments: v),
                      ),
                    ),
                    _divider(),
                    _buildToggleItem(
                      icon: Icons.repeat_rounded,
                      label: 'Allow reuse of content',
                      subtitle: 'Duet, Stitch, Stickers, and add to Story',
                      value: _options.allowReuse,
                      onChanged: (v) => setState(
                        () => _options = _options.copyWith(allowReuse: v),
                      ),
                    ),
                  ]),
                  SizedBox(height: 20.h),
                  _buildSectionLabel('Advanced settings'),
                  SizedBox(height: 8.h),
                  _buildCard([
                    _buildToggleItem(
                      icon: Icons.campaign_outlined,
                      label: 'Content disclosure and ads',
                      value: _options.contentDisclosureAds,
                      onChanged: (v) => setState(
                        () => _options = _options.copyWith(contentDisclosureAds: v),
                      ),
                    ),
                    _divider(),
                    _buildAlternativeTextItem(),
                    _divider(),
                    _buildToggleItem(
                      icon: Icons.auto_awesome_outlined,
                      label: 'AI-generated content',
                      subtitle: 'Label content made with AI',
                      value: _options.aiGeneratedContent,
                      onChanged: (v) => setState(
                        () => _options = _options.copyWith(aiGeneratedContent: v),
                      ),
                    ),
                    _divider(),
                    _buildToggleItem(
                      icon: Icons.shopping_bag_outlined,
                      label: 'Identify similar products',
                      subtitle: 'Tag products that appear in your post',
                      value: _options.identifySimilarProducts,
                      onChanged: (v) => setState(
                        () => _options = _options.copyWith(identifySimilarProducts: v),
                      ),
                    ),
                    _divider(),
                    _buildToggleItem(
                      icon: Icons.image_search_outlined,
                      label: 'Allow visual search',
                      subtitle: 'Let people search using your content',
                      value: _options.allowVisualSearch,
                      onChanged: (v) => setState(
                        () => _options = _options.copyWith(allowVisualSearch: v),
                      ),
                    ),
                    _divider(),
                    _buildToggleItem(
                      icon: Icons.save_alt_rounded,
                      label: 'Save to device',
                      subtitle: 'Save a copy after posting',
                      value: _options.saveToDevice,
                      onChanged: (v) => setState(
                        () => _options = _options.copyWith(saveToDevice: v),
                      ),
                    ),
                    _divider(),
                    _buildToggleItem(
                      icon: Icons.branding_watermark_outlined,
                      label: 'Save posts with watermark',
                      subtitle: 'Include watermark when saving',
                      value: _options.saveWithWatermark,
                      onChanged: (v) => setState(
                        () => _options = _options.copyWith(saveWithWatermark: v),
                      ),
                    ),
                    _divider(),
                    _buildToggleItem(
                      icon: Icons.people_outline,
                      label: 'Audience controls',
                      subtitle: 'Restrict to viewers aged 18+',
                      value: _options.audienceControls,
                      onChanged: (v) => setState(
                        () => _options = _options.copyWith(audienceControls: v),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 12.sp,
        fontWeight: FontWeight.w400,
        color: Colors.white.withOpacity(0.8),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }

  Widget _divider() {
    return Divider(color: Colors.white.withOpacity(0.08), height: 1);
  }

  Widget _buildToggleItem({
    required IconData icon,
    required String label,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70, size: 22.w),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                  ),
                ),
                if (subtitle != null) ...[
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 8.w),
          SizedBox(
            height: 24.h,
            width: 42.w,
            child: Switch.adaptive(
              value: value,
              onChanged: onChanged,
              activeColor: const Color(0xFFFF467E),
              activeTrackColor: const Color(0xFFFF467E).withOpacity(0.4),
              inactiveThumbColor: Colors.white54,
              inactiveTrackColor: Colors.white.withOpacity(0.15),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlternativeTextItem() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        final controller = TextEditingController(text: _options.alternativeText ?? '');
        final result = await showDialog<String>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF2A2A2A),
            title: Text(
              'Alternative text',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            content: TextField(
              controller: controller,
              style: GoogleFonts.poppins(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Describe your content for accessibility',
                hintStyle: GoogleFonts.poppins(color: Colors.white54),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              maxLines: 3,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.white70)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, controller.text.trim()),
                child: Text('Save', style: GoogleFonts.poppins(color: const Color(0xFFFF467E))),
              ),
            ],
          ),
        );
        if (result != null && mounted) {
          setState(() => _options = _options.copyWith(alternativeText: result.isEmpty ? null : result));
        }
      },
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Row(
          children: [
            Icon(Icons.text_fields, color: Colors.white70, size: 22.w),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add alternative text',
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    _options.alternativeText?.isNotEmpty == true
                        ? _options.alternativeText!
                        : 'Describe your content for accessibility',
                    style: GoogleFonts.poppins(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w400,
                      color: _options.alternativeText?.isNotEmpty == true
                          ? const Color(0xFFFF467E)
                          : Colors.white.withOpacity(0.5),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.white54, size: 22.w),
          ],
        ),
      ),
    );
  }

  Widget _buildChevronItem({
    required IconData icon,
    required String label,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Row(
          children: [
            Icon(icon, color: Colors.white70, size: 22.w),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withOpacity(0.5),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.white54, size: 22.w),
          ],
        ),
      ),
    );
  }
}
