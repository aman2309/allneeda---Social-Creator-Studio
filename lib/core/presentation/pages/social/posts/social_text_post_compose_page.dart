import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';

/// Text post composition screen (Figma 12-37555).
/// When text mode is tapped, this full-screen page appears with:
/// - Bg color options, text styling options, text input
/// - Send/Next proceeds to style selection screen
class SocialTextPostComposePage extends StatefulWidget {
  const SocialTextPostComposePage({
    super.key,
    this.initialTextPostContent,
    this.initialBgColor,
    this.selectedStyleIndex = 0,
    this.returnToStyleSelect = false,
    this.openColorOptionsOnStart = false,
  });

  /// When set, pre-fills the editor (e.g. returning from style select via Aa).
  final String? initialTextPostContent;
  final int? initialBgColor;

  /// Template index to preserve on [returnToStyleSelect].
  final int selectedStyleIndex;

  /// Pops with updated content instead of pushing style select again.
  final bool returnToStyleSelect;

  /// Opens the background color row immediately (palette from style select).
  final bool openColorOptionsOnStart;

  @override
  State<SocialTextPostComposePage> createState() =>
      _SocialTextPostComposePageState();
}

/// Text style preset (Figma: Aa row with different styles)
enum _TextStylePreset { regular, bold, italic, uppercase }

class _SocialTextPostComposePageState extends State<SocialTextPostComposePage> {
  static const int _maxChars = 1000;

  final TextEditingController _textController = TextEditingController();
  Color _bgColor = const Color(0xFF101010); // Coral-pink default
  Color _textColor = Colors.white;
  TextAlign _textAlign = TextAlign.center;
  bool _hasBackground = false;
  Color _textBgColor = Colors.black.withValues(alpha: 0.5);
  double _fontSize = 24;
  _TextStylePreset _textStylePreset = _TextStylePreset.regular;

  bool _showStyleOptions = false;
  bool _showColorOptions = false;

  static const List<Color> _bgColorOptions = [
    Color(0xFF101010),
    Color(0xFFFF6B6B),
    Color(0xFFFF9557),
    Color(0xFF2A2A2A),
    Colors.black,
    Colors.white,
    Colors.blue,
    Colors.green,
    Colors.purple,
  ];

  static const List<Color> _textColorOptions = [
    Colors.white,
    Colors.black,
    Colors.red,
    Colors.yellow,
    Colors.blue,
    Colors.green,
  ];

  @override
  void initState() {
    super.initState();
    _hydrateFromInitialContent();
    if (widget.openColorOptionsOnStart) {
      _showColorOptions = true;
    }
  }

  void _hydrateFromInitialContent() {
    final raw = widget.initialTextPostContent;
    if (raw == null || raw.isEmpty) return;

    try {
      final list = jsonDecode(raw) as List;
      if (list.isEmpty || list.first is! Map) return;
      final item = Map<String, dynamic>.from(list.first as Map);

      final text = item['text'] as String? ?? '';
      _textController.text = text;

      final textColorHex = item['textColor'] as String?;
      if (textColorHex != null) {
        final parsed = _parseHexColor(textColorHex);
        if (parsed != null) _textColor = parsed;
      }

      final bgHex = item['backgroundColor'] as String?;
      if (item['hasBackground'] as bool? ?? false) {
        _hasBackground = true;
        final parsedBg = bgHex != null ? _parseHexColor(bgHex) : null;
        if (parsedBg != null) _textBgColor = parsedBg;
      }

      _textAlign = _parseAlign(item['alignment'] as String?);
      _fontSize = (item['fontSize'] as num?)?.toDouble() ?? 24;

      if (item['isUppercase'] as bool? ?? false) {
        _textStylePreset = _TextStylePreset.uppercase;
      } else if (item['fontWeight'] == 'bold') {
        _textStylePreset = _TextStylePreset.bold;
      } else if (item['fontStyle'] == 'italic') {
        _textStylePreset = _TextStylePreset.italic;
      }
    } catch (_) {
      // Keep defaults if JSON is invalid.
    }

    if (widget.initialBgColor != null) {
      _bgColor = Color(widget.initialBgColor!);
    }
  }

  Color? _parseHexColor(String hex) {
    if (!hex.startsWith('#') || hex.length < 7) return null;
    try {
      final h = hex.substring(1);
      final v = h.length == 8
          ? int.parse(h, radix: 16)
          : int.parse('FF$h', radix: 16);
      return Color(v);
    } catch (_) {
      return null;
    }
  }

  TextAlign _parseAlign(String? a) {
    switch (a?.toLowerCase()) {
      case 'left':
        return TextAlign.left;
      case 'right':
        return TextAlign.right;
      default:
        return TextAlign.center;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _onProceed() {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please type a message'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final displayText = _textStylePreset == _TextStylePreset.uppercase
        ? text.toUpperCase()
        : text;
    final canvasSize = MediaQuery.sizeOf(context);
    final item = SocialTextOverlayItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: displayText,
      position: SocialTextOverlayItem.computeCenteredPosition(
        canvasSize: canvasSize,
        text: displayText,
        textStyle: TextStyle(
          fontSize: _fontSize,
          fontWeight: _textStylePreset == _TextStylePreset.bold
              ? FontWeight.w700
              : FontWeight.w500,
          fontStyle: _textStylePreset == _TextStylePreset.italic
              ? FontStyle.italic
              : FontStyle.normal,
        ),
        hasBackground: _hasBackground,
        alignment: _textAlign,
        textDirection: Directionality.of(context),
      ),
      color: _textColor,
      alignment: _textAlign,
      hasBackground: _hasBackground,
      fontSize: _fontSize,
      backgroundColor: _hasBackground ? _textBgColor : null,
      fontWeight: _textStylePreset == _TextStylePreset.bold
          ? FontWeight.w700
          : FontWeight.w500,
      fontStyle: _textStylePreset == _TextStylePreset.italic
          ? FontStyle.italic
          : FontStyle.normal,
      isUppercase: _textStylePreset == _TextStylePreset.uppercase,
      overlayFontFamily: _textStylePreset == _TextStylePreset.uppercase
          ? SocialOverlayFontFamily.oswald
          : SocialOverlayFontFamily.poppins,
    );

    final textPostItems = [
      {...item.toJson(), 'id': item.id},
    ];
    final textPostContent = jsonEncode(textPostItems);

    if (!mounted) return;

    if (widget.returnToStyleSelect) {
      context.pop<Map<String, dynamic>>({
        'textPostContent': textPostContent,
        'bgColor': _bgColor.toARGB32(),
        'selectedStyleIndex': widget.selectedStyleIndex,
      });
      return;
    }

    context.push(
      AppRoutes.socialTextPostStyleSelect,
      extra: {
        'textPostContent': textPostContent,
        'bgColor': _bgColor.toARGB32(),
        'selectedStyleIndex': 0,
      },
    );
  }

  void _toggleStyleOptions() {
    setState(() {
      _showStyleOptions = !_showStyleOptions;
      if (_showStyleOptions) _showColorOptions = false;
    });
  }

  void _toggleColorOptions() {
    setState(() {
      _showColorOptions = !_showColorOptions;
      if (_showColorOptions) _showStyleOptions = false;
    });
  }

  Widget _styleIcon(IconData icon, TextAlign align) {
    return IconButton(
      icon: Icon(
        icon,
        color: _textAlign == align ? Colors.white : Colors.white54,
        size: 22.sp,
      ),
      onPressed: () => setState(() => _textAlign = align),
    );
  }

  TextStyle _getTextStyle() {
    final base = GoogleFonts.poppins(color: _textColor, fontSize: _fontSize.sp);
    switch (_textStylePreset) {
      case _TextStylePreset.bold:
        return base.copyWith(fontWeight: FontWeight.w700);
      case _TextStylePreset.italic:
        return base.copyWith(fontStyle: FontStyle.italic);
      case _TextStylePreset.uppercase:
        return base.copyWith(fontWeight: FontWeight.w600);
      default:
        return base.copyWith(fontWeight: FontWeight.w500);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Header - Back, Aa, Palette (Figma)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_outlined,
                      color: Colors.white,
                    ),
                    onPressed: () => context.pop(),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Text(
                      'Aa',
                      style: TextStyle(
                        color: _showStyleOptions
                            ? Colors.white
                            : Colors.white70,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: _toggleStyleOptions,
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.palette_outlined,
                      color: _showColorOptions ? Colors.white : Colors.white70,
                    ),
                    onPressed: _toggleColorOptions,
                  ),
                ],
              ),
            ),
            // Inline Aa style row (Figma - horizontal scroll of style options)
            if (_showStyleOptions) ...[
              Container(
                color: Colors.black.withValues(alpha: 0.3),
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 48.h,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        children: _TextStylePreset.values.map((preset) {
                          final isSelected = _textStylePreset == preset;
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _textStylePreset = preset),
                            child: Container(
                              width: 48.w,
                              height: 48.w,
                              margin: EdgeInsets.only(right: 8.w),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white24,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Aa',
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.black
                                      : Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: preset == _TextStylePreset.bold
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  fontStyle: preset == _TextStylePreset.italic
                                      ? FontStyle.italic
                                      : FontStyle.normal,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'Text color',
                      style: TextStyle(color: Colors.white70, fontSize: 12.sp),
                    ),
                    SizedBox(height: 8.h),
                    SizedBox(
                      height: 36.h,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        children: _textColorOptions.map((c) {
                          final isSelected = _textColor == c;
                          return GestureDetector(
                            onTap: () => setState(() => _textColor = c),
                            child: Container(
                              width: 36.w,
                              height: 36.w,
                              margin: EdgeInsets.only(right: 8.w),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: c,
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        _styleIcon(Icons.format_align_left, TextAlign.left),
                        _styleIcon(Icons.format_align_center, TextAlign.center),
                        _styleIcon(Icons.format_align_right, TextAlign.right),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            // Inline color palette row (Figma - horizontal scroll of color swatches)
            if (_showColorOptions) ...[
              Container(
                height: 48.h,
                margin: EdgeInsets.only(bottom: 8.h),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  children: _bgColorOptions.map((c) {
                    final isSelected = _bgColor == c;
                    return GestureDetector(
                      onTap: () => setState(() => _bgColor = c),
                      child: Container(
                        width: 48.w,
                        height: 48.w,
                        margin: EdgeInsets.only(right: 8.w),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: c,
                          border: Border.all(
                            color: isSelected
                                ? Colors.white
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 20.sp,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
            // Preview area - full width (Figma)
            Expanded(
              child: GestureDetector(
                onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
                child: Container(
                  width: double.infinity,
                  color: _bgColor,
                  child: TextField(
                    controller: _textController,
                    onChanged: (_) => setState(() {}),
                    maxLength: _maxChars,
                    maxLines: null,
                    expands: true,
                    textAlign: _textAlign,
                    textAlignVertical: TextAlignVertical.center,
                    textCapitalization:
                        _textStylePreset == _TextStylePreset.uppercase
                        ? TextCapitalization.characters
                        : TextCapitalization.sentences,

                    style: _getTextStyle().copyWith(
                      fontSize: 30.sp,
                      height: 1.35,
                    ),

                    cursorColor: Colors.white,
                    cursorWidth: 2,

                    decoration: InputDecoration(
                      hintText: "What's on your mind?",

                      hintStyle: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: .28),
                        fontSize: 25.sp,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                      ),

                      filled: true,
                      fillColor: _bgColor,

                      contentPadding: EdgeInsets.symmetric(horizontal: 28.w),

                      counterText: "",

                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,

                      isCollapsed: true,
                    ),
                  ),
                ),
              ),
            ),
            // Bottom bar - Message count + Send (Next) button
            Container(
              // width: double.infinity,
              // padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              // color: const Color(0xFF2A2A2A),
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 18.h),
              decoration: const BoxDecoration(
                color: Color(0xFF101010),
                border: Border(
                  top: BorderSide(color: Color(0xFF232323), width: .8),
                ),
              ),
              child: Row(
                children: [
                  // Text(
                  //   'Message ($remaining excluded)',
                  //   style: TextStyle(color: Colors.white54, fontSize: 12.sp),
                  // ),
                  const Spacer(),
                  _textController.text.isNotEmpty
                      ? GestureDetector(
                          onTap: _textController.text.isNotEmpty
                              ? _onProceed
                              : null,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 56.w,
                            height: 56.w,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18.r),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFF299FF1),
                                  Color(0xFFB33BC2),
                                  Color(0xFFF9246B),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0x55FF6B6B),
                                  blurRadius: 16,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 26.sp,
                            ),
                          ),
                        )
                      : SizedBox.shrink(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
