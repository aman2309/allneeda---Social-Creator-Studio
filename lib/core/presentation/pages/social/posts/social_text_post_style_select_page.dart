import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/create_post_service.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_song_bottom_sheet.dart';
import 'package:path_provider/path_provider.dart';

/// Text post style selection screen (Figma 82-38230).
/// - Music selection bar
/// - Preview of text post
/// - Select a style (bg options)
/// - Your Story (post to story) | Next (go to create post)
class SocialTextPostStyleSelectPage extends StatefulWidget {
  const SocialTextPostStyleSelectPage({
    super.key,
    required this.textPostContent,
    this.initialBgColor,
  });

  final String textPostContent;
  final int? initialBgColor;

  @override
  State<SocialTextPostStyleSelectPage> createState() =>
      _SocialTextPostStyleSelectPageState();
}

class _SocialTextPostStyleSelectPageState
    extends State<SocialTextPostStyleSelectPage> {
  final ValueNotifier<bool> _isPostingNotifier = ValueNotifier<bool>(false);

  Song? _selectedSong;
  int _selectedStyleIndex = 0;

  static const List<Color> _defaultStyleColors = [
    Color(0xFF2A2A2A),
    Color(0xFF1a3a2e),
    Color(0xFF2e3a5a),
    Color(0xFF5a2e3a),
    Color(0xFF3a2e5a),
  ];

  List<Color> get _styleColors {
    if (widget.initialBgColor != null) {
      return [
        Color(widget.initialBgColor!),
        ..._defaultStyleColors,
      ];
    }
    return _defaultStyleColors;
  }

  Color get _currentBgColor => _styleColors[_selectedStyleIndex];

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
        'textPostContent': widget.textPostContent,
        'selectedSong': _selectedSong,
      },
    );
  }

  String _getFirstText() {
    try {
      final list = jsonDecode(widget.textPostContent) as List;
      if (list.isNotEmpty && list.first is Map) {
        return (list.first as Map)['text'] as String? ?? '';
      }
    } catch (_) {}
    return '';
  }

  Future<File?> _generateCoverImage() async {
    try {
      final list = jsonDecode(widget.textPostContent) as List;
      if (list.isEmpty) return null;

      const size = 1080.0;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(
        recorder,
        Rect.fromLTWH(0, 0, size, size),
      );

      final bgColor = _currentBgColor;
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size, size),
        Paint()..color = bgColor,
      );

      var y = size * 0.2;
      final padding = 48.0;

      for (final item in list) {
        if (item is! Map) continue;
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

        final fontWeight = item['fontWeight'] == 'bold' ? FontWeight.w700 : FontWeight.w500;
        final fontStyle = item['fontStyle'] == 'italic' ? FontStyle.italic : FontStyle.normal;
        final displayText = (item['isUppercase'] as bool? ?? false) ? text.toUpperCase() : text;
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

        final x = padding;
        if (itemBg != null) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x - 16, y - 12, painter.width + 32, painter.height + 24),
              const Radius.circular(16),
            ),
            Paint()..color = itemBg,
          );
        }
        painter.paint(canvas, Offset(x, y));
        y += painter.height + 40;
      }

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
    } catch (e) {
      debugPrint('Error generating cover: $e');
      return null;
    }
  }

  Color? _parseHex(String? hex) {
    if (hex == null || !hex.startsWith('#') || hex.length < 7) return null;
    try {
      final h = hex.substring(1);
      final v = h.length == 8 ? int.parse(h, radix: 16) : int.parse('FF$h', radix: 16);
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
    return Scaffold(
      backgroundColor: const Color(0xFF2A2A2A),
      body: SafeArea(
        child: Column(
          children: [
            // Header with back and music
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                    onPressed: () => context.pop(),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: _addMusic,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.music_note, color: Colors.white70, size: 20.sp),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(
                                _selectedSong?.title ?? 'Add music',
                                style: TextStyle(
                                  color: _selectedSong != null ? Colors.white : Colors.white54,
                                  fontSize: 14.sp,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (_selectedSong != null)
                              GestureDetector(
                                onTap: () => setState(() => _selectedSong = null),
                                child: Icon(Icons.close, color: Colors.white70, size: 18.sp),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Preview - full width
            Expanded(
              child: _buildPreviewCard(),
            ),
            // Select a style
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select a style',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  SizedBox(
                    height: 72.h,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _styleColors.length,
                      itemBuilder: (context, index) {
                        final isSelected = _selectedStyleIndex == index;
                        final color = _styleColors[index];
                        return GestureDetector(
                          onTap: () => setState(() => _selectedStyleIndex = index),
                          child: Container(
                            width: 72.w,
                            height: 72.h,
                            margin: EdgeInsets.only(right: 12.w),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color: isSelected ? Colors.white : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                _getFirstText().isNotEmpty
                                    ? _getFirstText().substring(0, 1)
                                    : 'A',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 24.sp,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            // Your Story | Next
            Padding(
              padding: EdgeInsets.all(24.w),
              child: Row(
                children: [
                  Expanded(
                    child: ValueListenableBuilder<bool>(
                      valueListenable: _isPostingNotifier,
                      builder: (_, isPosting, __) => OutlinedButton(
                        onPressed: isPosting ? null : _postToStory,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.grey[800],
                          side: BorderSide(color: Colors.grey[600]!),
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                        ),
                        child: Text(
                          isPosting ? 'Posting...' : 'Your Story',
                          style: TextStyle(color: Colors.white, fontSize: 16.sp),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _goToCreatePost,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF467E),
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                      ),
                      child: Text(
                        'Next',
                        style: TextStyle(color: Colors.white, fontSize: 16.sp),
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

  Widget _buildPreviewCard() {
    try {
      final list = jsonDecode(widget.textPostContent) as List;
      if (list.isEmpty) return _emptyPreview();

      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: _currentBgColor,
        ),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: list.map<Widget>((item) {
            if (item is! Map) return const SizedBox.shrink();
            final text = item['text'] as String? ?? '';
            final textColor = _parseHex(item['textColor'] as String?) ?? Colors.white;
            final alignment = _parseAlign(item['alignment'] as String?);
            final fontSize = (item['fontSize'] as num?)?.toDouble() ?? 24.0;
            final hasBg = item['hasBackground'] as bool? ?? false;
            final itemBg = hasBg
                ? (_parseHex(item['backgroundColor'] as String?) ??
                    Colors.black.withOpacity(0.5))
                : null;
            final fontWeight = item['fontWeight'] == 'bold' ? FontWeight.w700 : FontWeight.w500;
            final fontStyle = item['fontStyle'] == 'italic' ? FontStyle.italic : FontStyle.normal;
            final displayText = (item['isUppercase'] as bool? ?? false) ? text.toUpperCase() : text;

            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Container(
                padding: itemBg != null
                    ? EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h)
                    : null,
                decoration: itemBg != null
                    ? BoxDecoration(
                        color: itemBg,
                        borderRadius: BorderRadius.circular(12.r),
                      )
                    : null,
                child: Text(
                  displayText,
                  textAlign: alignment,
                  style: GoogleFonts.poppins(
                    color: textColor,
                    fontSize: (fontSize * 1.2).clamp(16.0, 36.0).sp,
                    fontWeight: fontWeight,
                    fontStyle: fontStyle,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    } catch (_) {
      return _emptyPreview();
    }
  }

  Widget _emptyPreview() {
    return Container(
      decoration: BoxDecoration(
        color: _currentBgColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Center(
        child: Text(
          'Preview',
          style: TextStyle(color: Colors.white54, fontSize: 18.sp),
        ),
      ),
    );
  }
}
