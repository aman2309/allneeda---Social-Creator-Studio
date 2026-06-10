import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/create_post_service.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_song_bottom_sheet.dart';
import 'package:path_provider/path_provider.dart';

/// Figma text-story style screen: coral shell, glassy top bar (back, music, Aa, palette),
/// inset rounded 9:16 preview, horizontal style chips with live mini-previews, pill CTAs.
class SocialTextPostStyleSelectPage extends StatefulWidget {
  const SocialTextPostStyleSelectPage({
    super.key,
    required this.textPostContent,
    this.initialBgColor,
    this.initialSelectedStyleIndex = 0,
  });

  final String textPostContent;
  final int? initialBgColor;
  /// Restores carousel selection when returning from text/color edit (Aa / palette).
  final int initialSelectedStyleIndex;

  @override
  State<SocialTextPostStyleSelectPage> createState() =>
      _SocialTextPostStyleSelectPageState();
}

/// Solid or gradient card background (export + UI share the same model).
class _StoryStyle {
  const _StoryStyle.solid(this.color) : gradient = null;
  const _StoryStyle.gradient(this.gradient) : color = null;

  final Color? color;
  final Gradient? gradient;

  void paintBackground(Canvas canvas, Rect rect) {
    if (color != null) {
      canvas.drawRect(rect, Paint()..color = color!);
      return;
    }
    if (gradient != null) {
      final shader = gradient!.createShader(rect);
      canvas.drawRect(rect, Paint()..shader = shader);
    }
  }

  BoxDecoration boxDecoration({BorderRadiusGeometry? borderRadius}) {
    if (color != null) {
      return BoxDecoration(color: color, borderRadius: borderRadius);
    }
    return BoxDecoration(gradient: gradient, borderRadius: borderRadius);
  }

  bool _sameSolid(Color c) => color != null && color == c;
}

/// Procedural art drawn on top of [base] (photo-like story templates without bundled bitmaps).
enum _StoryArtLayer {
  none,
  mistyHills,
  waterfall,
  leather,
  ferns,
  blueAbstract,
  cherryBlossom,
  desertArch,
}

/// One selectable story template: gradient/solid base, optional art pass, damask, optional emoji.
class _TextStoryTemplate {
  const _TextStoryTemplate({
    required this.base,
    this.art = _StoryArtLayer.none,
    this.showDamask = false,
    this.emoji,
    this.emojiAlignment = Alignment.center,
  });

  final _StoryStyle base;
  final _StoryArtLayer art;
  final bool showDamask;
  final String? emoji;
  final Alignment emojiAlignment;

  BoxDecoration boxDecoration({BorderRadiusGeometry? borderRadius}) =>
      base.boxDecoration(borderRadius: borderRadius);

  void paintLayers(Canvas canvas, Rect rect) {
    canvas.save();
    canvas.clipRect(rect);
    canvas.translate(rect.left, rect.top);
    final inner = Rect.fromLTWH(0, 0, rect.width, rect.height);
    base.paintBackground(canvas, inner);
    _StoryArtPatterns.paintArt(canvas, inner, art);
    if (showDamask) {
      const _DamaskPatternPainter().paint(canvas, inner.size);
    }
    canvas.restore();
  }
}

class _SocialTextPostStyleSelectPageState
    extends State<SocialTextPostStyleSelectPage> {
  final ValueNotifier<bool> _isPostingNotifier = ValueNotifier<bool>(false);

  Song? _selectedSong;
  late int _selectedStyleIndex;
  late String _textPostContent;
  late int? _composeBgColor;

  @override
  void initState() {
    super.initState();
    _textPostContent = widget.textPostContent;
    _composeBgColor = widget.initialBgColor;
    _selectedStyleIndex = widget.initialSelectedStyleIndex;
  }

  /// Story templates aligned with design: charcoal+fox, hills, waterfall, leather+snake,
  /// ferns, blue texture, cherry blossom, desert arch.
  static const List<_TextStoryTemplate> _presetTemplates = [
    _TextStoryTemplate(
      base: _StoryStyle.gradient(
        LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF151515),
            Color(0xFF2E2E2E),
            Color(0xFF222222),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      showDamask: true,
      emoji: '🦊',
      emojiAlignment: Alignment(0, -0.88),
    ),
    _TextStoryTemplate(
      base: _StoryStyle.gradient(
        LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFD4B8),
            Color(0xFFB8C892),
            Color(0xFF6B7D52),
            Color(0xFF3D4A35),
            Color(0xFF2A3228),
          ],
          stops: [0.0, 0.32, 0.58, 0.82, 1.0],
        ),
      ),
      art: _StoryArtLayer.mistyHills,
    ),
    _TextStoryTemplate(
      base: _StoryStyle.gradient(
        LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0A1C18),
            Color(0xFF143D32),
            Color(0xFF1E5C4A),
            Color(0xFF2A6B55),
            Color(0xFF1A3D30),
          ],
          stops: [0.0, 0.25, 0.5, 0.72, 1.0],
        ),
      ),
      art: _StoryArtLayer.waterfall,
    ),
    _TextStoryTemplate(
      base: _StoryStyle.gradient(
        LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1A3328),
            Color(0xFF244236),
            Color(0xFF1E382E),
          ],
        ),
      ),
      art: _StoryArtLayer.leather,
      emoji: '🐍',
      emojiAlignment: Alignment(0, 0.82),
    ),
    _TextStoryTemplate(
      base: _StoryStyle.gradient(
        LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0D1A0F),
            Color(0xFF1B3D24),
            Color(0xFF2D5A32),
            Color(0xFF1F4A28),
          ],
          stops: [0.0, 0.35, 0.7, 1.0],
        ),
      ),
      art: _StoryArtLayer.ferns,
    ),
    _TextStoryTemplate(
      base: _StoryStyle.gradient(
        LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE8F2FA),
            Color(0xFFD0E4F4),
            Color(0xFFB8D4EC),
          ],
        ),
      ),
      art: _StoryArtLayer.blueAbstract,
    ),
    _TextStoryTemplate(
      base: _StoryStyle.gradient(
        LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFF6FA),
            Color(0xFFFFE0EE),
            Color(0xFFFFC2D8),
            Color(0xFFE8A8C8),
          ],
          stops: [0.0, 0.35, 0.65, 1.0],
        ),
      ),
      art: _StoryArtLayer.cherryBlossom,
    ),
    _TextStoryTemplate(
      base: _StoryStyle.gradient(
        LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF87B8E0),
            Color(0xFFC9A882),
            Color(0xFFD4B896),
            Color(0xFFB8956E),
          ],
          stops: [0.0, 0.42, 0.68, 1.0],
        ),
      ),
      art: _StoryArtLayer.desertArch,
    ),
    // Legacy solid / gradient presets (kept alongside Figma-style story templates).
    _TextStoryTemplate(
      base: _StoryStyle.gradient(
        LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF151515),
            Color(0xFF2E2E2E),
            Color(0xFF222222),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      showDamask: true,
    ),
    _TextStoryTemplate(
      base: _StoryStyle.gradient(
        LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Color(0xFF3D2817),
            Color(0xFF5A7238),
            Color(0xFF87A878),
            Color(0xFFD4A574),
            Color(0xFFFFB366),
          ],
          stops: [0.0, 0.28, 0.52, 0.78, 1.0],
        ),
      ),
    ),
    _TextStoryTemplate(
      base: _StoryStyle.gradient(
        LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF08251F),
            Color(0xFF124A3C),
            Color(0xFF1A6B5C),
            Color(0xFF3A8FA4),
            Color(0xFF6BB8C9),
          ],
        ),
      ),
    ),
    _TextStoryTemplate(base: _StoryStyle.solid(Color(0xFF2D6A4F))),
    _TextStoryTemplate(base: _StoryStyle.solid(Color(0xFFFF8080))),
    _TextStoryTemplate(base: _StoryStyle.solid(Color(0xFF1A2744))),
    _TextStoryTemplate(base: _StoryStyle.solid(Color(0xFF5A2E3A))),
  ];

  static const Color _kScreenCoral = Color(0xFFFF8080);
  static const Color _kOverlayDark = Color(0x66000000);
  static const Color _kNextRed = Color(0xFFD32F2F);
  static const Color _kYourStoryGrey = Color(0xFFE0E0E0);

  List<_TextStoryTemplate> get _templates {
    final out = List<_TextStoryTemplate>.from(_presetTemplates);
    final init = _composeBgColor;
    if (init != null) {
      final c = Color(init);
      final exists = out.any((t) => t.base._sameSolid(c));
      if (!exists) {
        out.insert(0, _TextStoryTemplate(base: _StoryStyle.solid(c)));
      }
    }
    return out;
  }

  _TextStoryTemplate get _currentTemplate {
    final list = _templates;
    final i = _selectedStyleIndex.clamp(0, list.length - 1);
    return list[i];
  }

  static Offset _emojiTopLeft(Rect rect, Alignment align, Size child) {
    return Offset(
      rect.left + (rect.width - child.width) * (align.x + 1) / 2,
      rect.top + (rect.height - child.height) * (align.y + 1) / 2,
    );
  }

  static void _paintEmojiOnCanvas(
    Canvas canvas,
    Rect rect,
    _TextStoryTemplate template,
  ) {
    final emoji = template.emoji;
    if (emoji == null) return;
    final fs = rect.shortestSide * 0.13;
    final tp = TextPainter(
      text: TextSpan(text: emoji, style: TextStyle(fontSize: fs)),
      textDirection: TextDirection.ltr,
    )..layout();
    final o = _emojiTopLeft(rect, template.emojiAlignment, tp.size);
    tp.paint(canvas, o);
  }

  Future<void> _addMusic() async {
    final song = await AddSongBottomSheet.show(context);
    if (song != null && mounted) {
      setState(() => _selectedSong = song);
    }
  }

  Future<void> _postToStory() async {
    if (_isPostingNotifier.value) return;

    final coverFile = await _generateCoverImage();
    if (coverFile == null || !mounted) return;

    _isPostingNotifier.value = true;
    await CreatePostService.submitStory(
      context: context,
      images: [
        SelectedImage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          path: coverFile.path,
        ),
      ],
      videos: const [],
      caption: _getFirstText(),
      hashtags: '',
      isPostingNotifier: _isPostingNotifier,
      selectedMusic: _selectedSong?.title,
      trackId: _selectedSong?.trackId,
      songImage: _selectedSong?.albumArtUrl,
    );
    if (mounted) _isPostingNotifier.value = false;
  }

  void _goToCreatePost() async {
    final coverFile = await _generateCoverImage();
    if (coverFile == null || !mounted) return;

    context.push(
      AppRoutes.socialCreatePost,
      extra: {
        'images': [
          SelectedImage(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            path: coverFile.path,
          ),
        ],
        'videos': <SelectedVideo>[],
        'isTextPost': true,
        'textPostContent': _textPostContent,
        'textPostTemplateIndex': _selectedStyleIndex,
        'textPostBgColor': _composeBgColor,
        'selectedSong': _selectedSong,
      },
    );
  }

  Future<void> _openTextEditor({bool openColorOptions = false}) async {
    final result = await context.push<Map<String, dynamic>>(
      AppRoutes.socialTextPostCompose,
      extra: {
        'textPostContent': _textPostContent,
        'bgColor': _composeBgColor,
        'selectedStyleIndex': _selectedStyleIndex,
        'returnToStyleSelect': true,
        'openColorOptions': openColorOptions,
      },
    );
    if (!mounted || result == null) return;

    setState(() {
      final content = result['textPostContent'];
      if (content is String && content.isNotEmpty) {
        _textPostContent = content;
      }
      final styleIndex = result['selectedStyleIndex'];
      if (styleIndex is int) {
        _selectedStyleIndex = styleIndex;
      }
      final bg = result['bgColor'];
      if (bg is int) {
        _composeBgColor = bg;
      }
      final templates = _templates;
      _selectedStyleIndex =
          _selectedStyleIndex.clamp(0, templates.length - 1);
    });
  }

  String _getFirstText() {
    try {
      final list = jsonDecode(_textPostContent) as List;
      if (list.isNotEmpty && list.first is Map) {
        return (list.first as Map)['text'] as String? ?? '';
      }
    } catch (_) {}
    return '';
  }

  List<Map<String, dynamic>> _parsedItems() {
    try {
      final list = jsonDecode(_textPostContent) as List;
      return list.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return [];
    }
  }

  Future<File?> _generateCoverImage() async {
    return TextPostCoverGenerator.generate(
      textPostContent: _textPostContent,
      templateIndex: _selectedStyleIndex,
      initialBgColor: _composeBgColor,
    );
  }

  Color? _parseHex(String? hex) {
    if (hex == null || !hex.startsWith('#') || hex.length < 7) return null;
    try {
      final h = hex.substring(1);
      final v =
          h.length == 8 ? int.parse(h, radix: 16) : int.parse('FF$h', radix: 16);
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
    _isPostingNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final templates = _templates;

    return Scaffold(
      backgroundColor: _kScreenCoral,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 8.h),
              child: Row(
                children: [
                  _glassIconButton(
                    onTap: () => context.pop(),
                    circular: true,
                    child: Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                      size: 18.sp,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(child: _musicPill(loc)),
                  SizedBox(width: 10.w),
                  _glassIconButton(
                    onTap: _openTextEditor,
                    circular: false,
                    child: Text(
                      'Aa',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  _glassIconButton(
                    onTap: () => _openTextEditor(openColorOptions: true),
                    circular: false,
                    child: Icon(
                      Icons.palette_outlined,
                      color: Colors.white,
                      size: 22.sp,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 4.h, 20, 8.h),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final maxW = constraints.maxWidth;
                    final maxH = constraints.maxHeight;
                    if (maxW <= 0 || maxH <= 0) {
                      return const SizedBox.shrink();
                    }
                    // Full width (no side letterboxing). 9:16 height from width; clip if too tall.
                    final storyH = maxW * (16 / 9);
                    return ClipRect(
                      child: SizedBox(
                        width: maxW,
                        height: maxH,
                        child: Align(
                          alignment: Alignment.center,
                          child: SizedBox(
                            width: maxW,
                            height: storyH,
                            child: _buildMainPreviewCard(),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.translate('socialTextPostSelectStyleTitle') ??
                        'Select a style',
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  SizedBox(
                    height: 118.h,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: templates.length,
                      separatorBuilder: (_, __) => SizedBox(width: 10.w),
                      itemBuilder: (context, index) {
                        final isSelected = _selectedStyleIndex == index;
                        return _styleThumbnail(
                          template: templates[index],
                          index: index,
                          selected: isSelected,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
              child: Row(
                children: [
                  Expanded(
                    child: ValueListenableBuilder<bool>(
                      valueListenable: _isPostingNotifier,
                      builder: (_, isPosting, __) => Material(
                        color: _kYourStoryGrey,
                        borderRadius: BorderRadius.circular(999),
                        child: InkWell(
                          onTap: isPosting ? null : _postToStory,
                          borderRadius: BorderRadius.circular(999),
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            child: Center(
                              child: Text(
                                isPosting
                                    ? (loc.translate('socialTextPostPosting') ??
                                        'Posting...')
                                    : (loc.translate('socialTextPostYourStory') ??
                                        'Your Story'),
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Material(
                      color: _kNextRed,
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        onTap: _goToCreatePost,
                        borderRadius: BorderRadius.circular(999),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          child: Center(
                            child: Text(
                              loc.translate('commonNext') ?? 'Next',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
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
          ],
        ),
      ),
    );
  }

  Widget _glassIconButton({
    required VoidCallback onTap,
    required Widget child,
    required bool circular,
  }) {
    final size = 44.r;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder:
            circular ? const CircleBorder() : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14.r),
            ),
        child: Ink(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: _kOverlayDark,
            shape: circular ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: circular ? null : BorderRadius.circular(14.r),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }

  Widget _musicPill(AppLocalizations loc) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16.r),
      child: Ink(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: _kOverlayDark,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            InkWell(
              onTap: _addMusic,
              borderRadius: BorderRadius.circular(12.r),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
                child: Icon(Icons.music_note, color: Colors.white, size: 20.sp),
              ),
            ),
            Expanded(
              child: InkWell(
                onTap: _addMusic,
                borderRadius: BorderRadius.circular(8.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
                  child: Text(
                    _selectedSong?.title ??
                        (loc.translate('socialTextPostAddMusic') ?? 'Add music'),
                    style: TextStyle(
                      color: _selectedSong != null
                          ? Colors.white
                          : Colors.white70,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ),
            ),
            if (_selectedSong != null)
              IconButton(
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(minWidth: 36.w, minHeight: 36.h),
                onPressed: () => setState(() => _selectedSong = null),
                icon: Icon(Icons.close, color: Colors.white, size: 18.sp),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainPreviewCard() {
    final templates = _templates;
    final items = _parsedItems();
    if (items.isEmpty) {
      return _emptyPreviewCard();
    }

    final radius = BorderRadius.circular(28.r);
    final styleIdx = _selectedStyleIndex.clamp(0, templates.length - 1);
    final template = templates[styleIdx];
    return ClipRRect(
      borderRadius: radius,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: template.boxDecoration(),
          ),
          if (template.art != _StoryArtLayer.none)
            CustomPaint(
              painter: _StoryArtLayerPainter(layer: template.art),
            ),
          if (template.showDamask)
            const CustomPaint(
              painter: _DamaskPatternPainter(),
            ),
          if (template.emoji != null)
            Align(
              alignment: template.emojiAlignment,
              child: Padding(
                padding: EdgeInsets.only(
                  top: template.emojiAlignment.y < 0 ? 8.h : 0,
                  bottom: template.emojiAlignment.y > 0 ? 8.h : 0,
                ),
                child: Text(
                  template.emoji!,
                  style: TextStyle(fontSize: 36.sp),
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
            child: _buildTextColumn(items, fontScale: 1.0, useScreenUtil: true),
          ),
        ],
      ),
    );
  }

  Widget _styleThumbnail({
    required _TextStoryTemplate template,
    required int index,
    required bool selected,
  }) {
    final items = _parsedItems();
    final thumbRadius = BorderRadius.circular(18.r);
    final w = 72.w;

    return GestureDetector(
      onTap: () => setState(() => _selectedStyleIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: w,
        decoration: BoxDecoration(
          borderRadius: thumbRadius,
          border: Border.all(
            color: selected ? Colors.white : Colors.transparent,
            width: selected ? 2.5 : 0,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: thumbRadius,
          child: AspectRatio(
            aspectRatio: 9 / 16,
            child: Stack(
              fit: StackFit.expand,
              children: [
                DecoratedBox(decoration: template.boxDecoration()),
                if (template.art != _StoryArtLayer.none)
                  CustomPaint(
                    painter: _StoryArtLayerPainter(layer: template.art),
                  ),
                if (template.showDamask)
                  const CustomPaint(
                    painter: _DamaskPatternPainter(opacity: 0.12),
                  ),
                if (template.emoji != null)
                  Align(
                    alignment: template.emojiAlignment,
                    child: Text(
                      template.emoji!,
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                if (items.isNotEmpty)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: 180,
                      height: 320,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 28,
                        ),
                        child: _buildTextColumn(
                          items,
                          fontScale: 0.42,
                          useScreenUtil: false,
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

  Widget _buildTextColumn(
    List<Map<String, dynamic>> items, {
    required double fontScale,
    bool useScreenUtil = false,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < items.length; i++)
          _textBlockForItem(
            items[i],
            fontScale: fontScale,
            useScreenUtil: useScreenUtil,
          ),
      ],
    );
  }

  Widget _textBlockForItem(
    Map<String, dynamic> item, {
    required double fontScale,
    bool useScreenUtil = false,
  }) {
    final text = item['text'] as String? ?? '';
    final textColor = _parseHex(item['textColor'] as String?) ?? Colors.white;
    final alignment = _parseAlign(item['alignment'] as String?);
    final fontSize = (item['fontSize'] as num?)?.toDouble() ?? 24.0;
    final hasBg = item['hasBackground'] as bool? ?? false;
    final itemBg = hasBg
        ? (_parseHex(item['backgroundColor'] as String?) ??
            Colors.black.withOpacity(0.5))
        : null;
    final fontWeight =
        item['fontWeight'] == 'bold' ? FontWeight.w700 : FontWeight.w500;
    final fontStyle =
        item['fontStyle'] == 'italic' ? FontStyle.italic : FontStyle.normal;
    final displayText =
        (item['isUppercase'] as bool? ?? false) ? text.toUpperCase() : text;

    final rawSize = (fontSize * 1.2 * fontScale).clamp(10.0, 48.0);
    final displaySize = useScreenUtil ? rawSize.sp : rawSize;

    final bottomPad = useScreenUtil ? (12 * fontScale).h : 12.0 * fontScale;
    final hPad = useScreenUtil ? (16 * fontScale).w : 16.0 * fontScale;
    final vPad = useScreenUtil ? (12 * fontScale).h : 12.0 * fontScale;
    final br = useScreenUtil ? (12 * fontScale).r : 12.0 * fontScale;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPad),
      child: SizedBox(
        width: double.infinity,
        child: Container(
          padding: itemBg != null
              ? EdgeInsets.symmetric(horizontal: hPad, vertical: vPad)
              : null,
          decoration: itemBg != null
              ? BoxDecoration(
                  color: itemBg,
                  borderRadius: BorderRadius.circular(br),
                )
              : null,
          child: Text(
            displayText,
            textAlign: alignment,
            style: GoogleFonts.poppins(
              color: textColor,
              fontSize: displaySize,
              fontWeight: fontWeight,
              fontStyle: fontStyle,
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyPreviewCard() {
    final radius = BorderRadius.circular(28.r);
    final t = _currentTemplate;
    return ClipRRect(
      borderRadius: radius,
      child: DecoratedBox(
        decoration: t.boxDecoration(),
        child: Center(
          child: Text(
            AppLocalizations.of(context)
                    ?.translate('socialTextPostPreviewPlaceholder') ??
                'Preview',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 18.sp,
            ),
          ),
        ),
      ),
    );
  }
}

/// Procedural overlays for photo-like text-story templates (no external bitmaps).
class _StoryArtPatterns {
  static double _leatherNoise(double x, double y) =>
      0.5 + 0.5 * math.sin(x * 12.9898 + y * 78.233);

  static void paintArt(Canvas canvas, Rect r, _StoryArtLayer layer) {
    switch (layer) {
      case _StoryArtLayer.none:
        break;
      case _StoryArtLayer.mistyHills:
        _mistyHills(canvas, r);
        break;
      case _StoryArtLayer.waterfall:
        _waterfall(canvas, r);
        break;
      case _StoryArtLayer.leather:
        _leather(canvas, r);
        break;
      case _StoryArtLayer.ferns:
        _ferns(canvas, r);
        break;
      case _StoryArtLayer.blueAbstract:
        _blueAbstract(canvas, r);
        break;
      case _StoryArtLayer.cherryBlossom:
        _cherryBlossom(canvas, r);
        break;
      case _StoryArtLayer.desertArch:
        _desertArch(canvas, r);
        break;
    }
  }

  static void _mistyHills(Canvas canvas, Rect r) {
    final m = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 16; i++) {
      final t = i / 16.0;
      final cx = r.left + r.width * (0.12 + 0.76 * (0.5 + 0.5 * math.sin(t * math.pi * 2.3 + 0.4)));
      final cy = r.top + r.height * (0.18 + 0.5 * t);
      final rad = r.shortestSide * (0.28 + 0.06 * math.sin(i * 1.9));
      m.shader = ui.Gradient.radial(
        Offset(cx, cy),
        rad,
        [Colors.white.withOpacity(0.2), Colors.transparent],
        const [0.0, 1.0],
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy), width: rad * 2.4, height: rad * 1.5),
        m,
      );
    }
    final sun = Paint()
      ..shader = ui.Gradient.radial(
        Offset(r.right - r.width * 0.18, r.top + r.height * 0.12),
        r.shortestSide * 0.22,
        [const Color(0xFFFFF0DC).withOpacity(0.55), Colors.transparent],
        const [0.0, 1.0],
      );
    canvas.drawCircle(
      Offset(r.right - r.width * 0.18, r.top + r.height * 0.12),
      r.shortestSide * 0.28,
      sun,
    );
  }

  static void _waterfall(Canvas canvas, Rect r) {
    final path = Path()
      ..moveTo(r.left + r.width * 0.40, r.top)
      ..quadraticBezierTo(
        r.left + r.width * 0.52,
        r.top + r.height * 0.45,
        r.left + r.width * 0.48,
        r.bottom,
      )
      ..lineTo(r.left + r.width * 0.58, r.bottom)
      ..quadraticBezierTo(
        r.left + r.width * 0.56,
        r.top + r.height * 0.42,
        r.left + r.width * 0.62,
        r.top,
      )
      ..close();
    final water = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withOpacity(0.55),
          const Color(0xFF9FE5F0).withOpacity(0.45),
          Colors.white.withOpacity(0.2),
        ],
      ).createShader(r);
    canvas.drawPath(path, water);
    final mist = Paint()..color = Colors.white.withOpacity(0.12);
    for (var i = 0; i < 8; i++) {
      final y = r.top + r.height * (0.15 + i * 0.11);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(r.center.dx + (i - 4) * r.width * 0.04, y),
          width: r.width * 0.5,
          height: r.height * 0.04,
        ),
        mist,
      );
    }
    canvas.drawLine(
      Offset(r.left + r.width * 0.22, r.top + r.height * 0.56),
      Offset(r.left + r.width * 0.78, r.top + r.height * 0.54),
      Paint()
        ..color = const Color(0xFF2A2420).withOpacity(0.55)
        ..strokeWidth = r.shortestSide * 0.018
        ..strokeCap = StrokeCap.round,
    );
  }

  static void _leather(Canvas canvas, Rect r) {
    final step = r.shortestSide * 0.045;
    for (var y = r.top; y < r.bottom; y += step * 0.85) {
      for (var x = r.left; x < r.right; x += step) {
        final v = _leatherNoise(x, y);
        final c = Color.lerp(
          const Color(0xFF142820),
          const Color(0xFF355A48),
          v,
        )!;
        final ox = (_leatherNoise(y, x) - 0.5) * step * 0.35;
        final rr = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x + ox, y),
            width: step * 0.92,
            height: step * 0.55,
          ),
          Radius.circular(step * 0.22),
        );
        canvas.drawRRect(
          rr,
          Paint()
            ..color = c.withOpacity(0.55)
            ..style = PaintingStyle.fill,
        );
      }
    }
  }

  static void _ferns(Canvas canvas, Rect r) {
    final leaf = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 48; i++) {
      final t = i / 48.0;
      final baseX = r.left + r.width * (0.08 + 0.84 * (t * 1.07 % 1.0));
      final baseY = r.top + r.height * (0.05 + (t * 19.3 % 1.0) * 0.92);
      final len = r.shortestSide * (0.12 + 0.08 * (0.5 + 0.5 * math.sin(i * 2.1)));
      final ang = -math.pi * 0.35 + (i % 5) * 0.18;
      leaf.color = Color.lerp(
        const Color(0xFF1A3D22),
        const Color(0xFF4A8C54),
        0.35 + 0.65 * (0.5 + 0.5 * math.sin(i * 3.3)),
      )!.withOpacity(0.72);
      final p = Path()
        ..moveTo(baseX, baseY)
        ..quadraticBezierTo(
          baseX + math.cos(ang) * len * 0.5,
          baseY + math.sin(ang) * len * 0.5,
          baseX + math.cos(ang) * len,
          baseY + math.sin(ang) * len,
        )
        ..quadraticBezierTo(
          baseX + math.cos(ang + 0.35) * len * 0.55,
          baseY + math.sin(ang + 0.35) * len * 0.55,
          baseX,
          baseY,
        )
        ..close();
      canvas.drawPath(p, leaf);
    }
  }

  static void _blueAbstract(Canvas canvas, Rect r) {
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r.shortestSide * 0.0045;
    for (var pass = 0; pass < 2; pass++) {
      final dir = pass == 0 ? 1.0 : -1.2;
      ink.color = Color(0xFF1A3A5C).withOpacity(pass == 0 ? 0.32 : 0.22);
      for (var i = -30; i < 60; i++) {
        final x0 = r.left + i * r.width * 0.06;
        final y0 = r.top;
        final x1 = x0 + dir * r.height * 0.55;
        final y1 = r.bottom;
        canvas.drawLine(Offset(x0, y0), Offset(x1, y1), ink);
      }
    }
    final smudge = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF4A7AB0).withOpacity(0.18),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCenter(center: r.center, width: r.width, height: r.height));
    canvas.drawRect(r, smudge);
  }

  static void _cherryBlossom(Canvas canvas, Rect r) {
    final branch = Paint()
      ..color = const Color(0xFF5D4037).withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r.shortestSide * 0.012
      ..strokeCap = StrokeCap.round;
    final b = Path()
      ..moveTo(r.left - r.width * 0.05, r.top + r.height * 0.42)
      ..cubicTo(
        r.left + r.width * 0.25,
        r.top + r.height * 0.38,
        r.left + r.width * 0.35,
        r.top + r.height * 0.55,
        r.center.dx,
        r.top + r.height * 0.48,
      )
      ..cubicTo(
        r.left + r.width * 0.72,
        r.top + r.height * 0.42,
        r.right,
        r.top + r.height * 0.35,
        r.right + r.width * 0.02,
        r.top + r.height * 0.28,
      );
    canvas.drawPath(b, branch);
    final petal = Paint()..style = PaintingStyle.fill;
    final centers = <Offset>[
      Offset(r.left + r.width * 0.22, r.top + r.height * 0.38),
      Offset(r.left + r.width * 0.42, r.top + r.height * 0.32),
      Offset(r.left + r.width * 0.62, r.top + r.height * 0.36),
      Offset(r.left + r.width * 0.78, r.top + r.height * 0.3),
      Offset(r.left + r.width * 0.35, r.top + r.height * 0.52),
      Offset(r.left + r.width * 0.55, r.top + r.height * 0.58),
    ];
    for (final c in centers) {
      for (var k = 0; k < 5; k++) {
        final a = k * math.pi * 2 / 5;
        petal.color = Color(0xFFFFB7D5).withOpacity(0.85);
        canvas.drawCircle(
          Offset(c.dx + math.cos(a) * 5, c.dy + math.sin(a) * 5),
          r.shortestSide * 0.028,
          petal,
        );
      }
      petal.color = const Color(0xFFFFE4EE).withOpacity(0.9);
      canvas.drawCircle(c, r.shortestSide * 0.022, petal);
    }
  }

  static void _desertArch(Canvas canvas, Rect r) {
    final sky = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF7EB8E8),
          const Color(0xFFB9DDF5),
        ],
      ).createShader(Rect.fromLTWH(r.left, r.top, r.width, r.height * 0.52));
    canvas.drawRect(Rect.fromLTWH(r.left, r.top, r.width, r.height * 0.52), sky);
    final rock = Paint()..color = const Color(0xFFC4A574);
    final rockDark = Paint()..color = const Color(0xFF8D6E46);
    final arch = Path()
      ..moveTo(r.left, r.bottom)
      ..lineTo(r.left, r.top + r.height * 0.48)
      ..quadraticBezierTo(
        r.left + r.width * 0.15,
        r.top + r.height * 0.38,
        r.center.dx - r.width * 0.12,
        r.top + r.height * 0.42,
      )
      ..arcToPoint(
        Offset(r.center.dx + r.width * 0.12, r.top + r.height * 0.42),
        radius: Radius.circular(r.width * 0.22),
        clockwise: false,
      )
      ..quadraticBezierTo(
        r.right - r.width * 0.15,
        r.top + r.height * 0.38,
        r.right,
        r.top + r.height * 0.48,
      )
      ..lineTo(r.right, r.bottom)
      ..close();
    canvas.drawPath(arch, rock);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(r.center.dx, r.top + r.height * 0.52),
        width: r.width * 0.62,
        height: r.height * 0.38,
      ),
      math.pi * 1.05,
      math.pi * 0.9,
      false,
      rockDark..style = PaintingStyle.stroke..strokeWidth = r.shortestSide * 0.02,
    );
    canvas.drawRect(
      Rect.fromLTWH(r.left, r.top + r.height * 0.52, r.width, r.height * 0.48),
      Paint()..color = const Color(0xFFD4B896),
    );
    canvas.drawLine(
      Offset(r.left, r.top + r.height * 0.52),
      Offset(r.right, r.top + r.height * 0.52),
      Paint()..color = const Color(0xFFB8956E)..strokeWidth = 2,
    );
  }
}

class _StoryArtLayerPainter extends CustomPainter {
  _StoryArtLayerPainter({required this.layer});

  final _StoryArtLayer layer;

  @override
  void paint(Canvas canvas, Size size) {
    _StoryArtPatterns.paintArt(canvas, Offset.zero & size, layer);
  }

  @override
  bool shouldRepaint(covariant _StoryArtLayerPainter oldDelegate) =>
      oldDelegate.layer != layer;
}

/// Subtle wallpaper-like noise for the dark story card (Figma damask hint).
class _DamaskPatternPainter extends CustomPainter {
  const _DamaskPatternPainter({this.opacity = 0.14});

  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;

    final step = size.shortestSide / 9;
    for (var y = -step; y < size.height + step; y += step) {
      for (var x = -step; x < size.width + step; x += step) {
        final ox = x + ((y / step).floor() % 2) * (step * 0.5);
        canvas.drawCircle(Offset(ox, y), step * 0.18, paint);
      }
    }
    final curve = Paint()
      ..color = Colors.white.withOpacity(opacity * 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    for (var i = 0; i < 5; i++) {
      final r = size.shortestSide * (0.12 + i * 0.07);
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(size.width * 0.5, size.height * 0.42),
          width: r * 3.2,
          height: r * 3.2,
        ),
        -math.pi * 0.85,
        math.pi * 1.05,
        false,
        curve,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DamaskPatternPainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}

/// Renders text-post story covers (template + emoji + styled text).
class TextPostCoverGenerator {
  TextPostCoverGenerator._();

  static List<_TextStoryTemplate> templatesFor({int? initialBgColor}) {
    final out = List<_TextStoryTemplate>.from(
      _SocialTextPostStyleSelectPageState._presetTemplates,
    );
    if (initialBgColor != null) {
      final c = Color(initialBgColor);
      final exists = out.any((t) => t.base._sameSolid(c));
      if (!exists) {
        out.insert(0, _TextStoryTemplate(base: _StoryStyle.solid(c)));
      }
    }
    return out;
  }

  /// Template + emoji only (no text) — used as the text editor background while editing.
  static Future<File?> generateBackgroundOnly({
    required int templateIndex,
    int? initialBgColor,
  }) async {
    try {
      final templates = templatesFor(initialBgColor: initialBgColor);
      final template =
          templates[templateIndex.clamp(0, templates.length - 1)];

      const size = 1080.0;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(
        recorder,
        Rect.fromLTWH(0, 0, size, size),
      );

      final bgRect = Rect.fromLTWH(0, 0, size, size);
      template.paintLayers(canvas, bgRect);
      _SocialTextPostStyleSelectPageState._paintEmojiOnCanvas(
        canvas,
        bgRect,
        template,
      );

      return _encodePng(recorder, size);
    } catch (e) {
      debugPrint('Error generating text post background: $e');
      return null;
    }
  }

  static Future<File?> generate({
    required String textPostContent,
    required int templateIndex,
    int? initialBgColor,
  }) async {
    try {
      final list = jsonDecode(textPostContent) as List;
      if (list.isEmpty) return null;

      final templates = templatesFor(initialBgColor: initialBgColor);
      final template =
          templates[templateIndex.clamp(0, templates.length - 1)];

      const size = 1080.0;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(
        recorder,
        Rect.fromLTWH(0, 0, size, size),
      );

      final bgRect = Rect.fromLTWH(0, 0, size, size);
      template.paintLayers(canvas, bgRect);
      _SocialTextPostStyleSelectPageState._paintEmojiOnCanvas(
        canvas,
        bgRect,
        template,
      );

      const padding = 48.0;
      final canvasSize = const Size(size, size);
      var stackTop = size * 0.2;
      final mapItems = list.whereType<Map>().toList();
      final verticallyCenterSingle = mapItems.length == 1;

      for (var i = 0; i < mapItems.length; i++) {
        final item = mapItems[i];
        final text = item['text'] as String? ?? '';
        final textColorHex = item['textColor'] as String?;
        final textColor = _parseHex(textColorHex) ?? Colors.white;
        final alignment = _parseAlign(item['alignment'] as String?);
        final fontSize = (item['fontSize'] as num?)?.toDouble() ?? 24.0;
        final hasBg = item['hasBackground'] as bool? ?? false;
        final itemBg = hasBg
            ? (_parseHex(item['backgroundColor'] as String?) ??
                Colors.black.withOpacity(0.5))
            : null;

        final fontWeight =
            item['fontWeight'] == 'bold' ? FontWeight.w700 : FontWeight.w500;
        final fontStyle =
            item['fontStyle'] == 'italic' ? FontStyle.italic : FontStyle.normal;
        final displayText =
            (item['isUppercase'] as bool? ?? false) ? text.toUpperCase() : text;
        final fs = (fontSize * 2.5).clamp(24.0, 72.0);
        final style = TextStyle(
          color: textColor,
          fontSize: fs,
          fontWeight: fontWeight,
          fontStyle: fontStyle,
          fontFamily: GoogleFonts.poppins().fontFamily,
        );
        final painter = TextPainter(
          text: TextSpan(text: displayText, style: style),
          textAlign: alignment,
          textDirection: TextDirection.ltr,
          maxLines: 10,
        );
        painter.layout(maxWidth: size - padding * 2);

        final paintOffset = verticallyCenterSingle && i == 0
            ? SocialTextOverlayItem.paintOffsetForAlignedText(
                canvasSize: canvasSize,
                textPainter: painter,
                alignment: alignment,
                horizontalMargin: padding,
              )
            : SocialTextOverlayItem.paintOffsetForAlignedText(
                canvasSize: canvasSize,
                textPainter: painter,
                alignment: alignment,
                horizontalMargin: padding,
                verticallyCenter: false,
                verticalTop: stackTop,
              );

        if (itemBg != null) {
          const bgPadH = 16.0;
          const bgPadV = 12.0;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                paintOffset.dx - bgPadH,
                paintOffset.dy - bgPadV,
                painter.width + bgPadH * 2,
                painter.height + bgPadV * 2,
              ),
              const Radius.circular(16),
            ),
            Paint()..color = itemBg,
          );
        }
        painter.paint(canvas, paintOffset);
        if (!verticallyCenterSingle) {
          stackTop += painter.height + 40;
        }
      }

      return _encodePng(recorder, size);
    } catch (e) {
      debugPrint('Error generating text post cover: $e');
      return null;
    }
  }

  static Future<File?> _encodePng(ui.PictureRecorder recorder, double size) async {
    final picture = recorder.endRecording();
    final image = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return null;

    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/text_post_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(byteData.buffer.asUint8List());
    image.dispose();
    picture.dispose();
    return file;
  }

  static Color? _parseHex(String? hex) {
    if (hex == null || !hex.startsWith('#') || hex.length < 7) return null;
    try {
      final h = hex.substring(1);
      final v =
          h.length == 8 ? int.parse(h, radix: 16) : int.parse('FF$h', radix: 16);
      return Color(v);
    } catch (_) {
      return null;
    }
  }

  static TextAlign _parseAlign(String? a) {
    switch (a?.toLowerCase()) {
      case 'left':
        return TextAlign.left;
      case 'right':
        return TextAlign.right;
      default:
        return TextAlign.center;
    }
  }
}
