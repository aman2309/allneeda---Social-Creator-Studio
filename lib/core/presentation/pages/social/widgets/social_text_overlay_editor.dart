import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';

/// Text overlay editor bottom sheet
class SocialTextOverlayEditor extends StatefulWidget {
  const SocialTextOverlayEditor({
    super.key,
    this.item,
    required this.onSave,
  });

  final SocialTextOverlayItem? item;
  final ValueChanged<SocialTextOverlayItem> onSave;

  static Future<SocialTextOverlayItem?> show(
    BuildContext context, {
    SocialTextOverlayItem? item,
  }) async {
    SocialTextOverlayItem? result;
    await showModalBottomSheet<SocialTextOverlayItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black.withOpacity(0.9),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16.w,
            right: 16.w,
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            top: 16.h,
          ),
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.45,
            child: SocialTextOverlayEditor(
              item: item,
              onSave: (editedItem) {
                result = editedItem;
                Navigator.of(ctx).pop(editedItem);
              },
            ),
          ),
        );
      },
    );
    return result;
  }

  @override
  State<SocialTextOverlayEditor> createState() =>
      _SocialTextOverlayEditorState();
}

class _SocialTextOverlayEditorState extends State<SocialTextOverlayEditor> {
  late TextEditingController _textController;
  late Color _currentTextColor;
  late Color _currentBackgroundColor;
  late TextAlign _currentTextAlign;
  late bool _currentHasBackground;
  late double _currentFontSize;

  static const List<Color> _bgColors = [
    Colors.black,
    Color(0xFF2A2A2A),
    Colors.white,
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.purple,
    Colors.orange,
  ];

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.item?.text ?? '');
    _currentTextColor = widget.item?.color ?? Colors.white;
    _currentBackgroundColor =
        widget.item?.backgroundColor ?? Colors.black.withOpacity(0.5);
    _currentTextAlign = widget.item?.alignment ?? TextAlign.center;
    _currentHasBackground = widget.item?.hasBackground ?? false;
    _currentFontSize = widget.item?.fontSize ?? 18;
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      Navigator.of(context).pop();
      return;
    }

    final canvasSize = SocialTextOverlayItem.overlayCanvasSize(context);
    final textStyle = GoogleFonts.poppins(
      fontSize: _currentFontSize.sp,
      fontWeight: FontWeight.w600,
    );
    final computedPosition = SocialTextOverlayItem.computeCenteredPosition(
      canvasSize: canvasSize,
      text: text,
      textStyle: textStyle,
      hasBackground: _currentHasBackground,
      alignment: _currentTextAlign,
      textDirection: Directionality.of(context),
    );
    final existing = widget.item;
    final position = existing == null
        ? computedPosition
        : existing.alignment != _currentTextAlign
            ? Offset(computedPosition.dx, existing.position.dy)
            : existing.position;

    final item = SocialTextOverlayItem(
      id: widget.item?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      position: position,
      color: _currentTextColor,
      alignment: _currentTextAlign,
      hasBackground: _currentHasBackground,
      fontSize: _currentFontSize,
      backgroundColor:
          _currentHasBackground ? _currentBackgroundColor : null,
      overlayFontFamily: SocialOverlayFontFamily.poppins,
      originalCanvasSize: widget.item?.originalCanvasSize ?? canvasSize,
    );

    widget.onSave(item);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            Text(
              'Text',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.check, color: Colors.white),
              onPressed: _handleSave,
            ),
          ],
        ),
        SizedBox(height: 8.h),
        TextField(
          controller: _textController,
          maxLines: null,
          textAlign: _currentTextAlign,
          style: GoogleFonts.poppins(
            color: _currentTextColor,
            fontSize: _currentFontSize.sp,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: 'Add text',
            hintStyle: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.6),
              fontSize: 16.sp,
              fontWeight: FontWeight.w400,
            ),
          ),
          cursorColor: _currentTextColor,
        ),
        SizedBox(height: 16.h),
        // Color palette
        SizedBox(
          height: 36.h,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final color in [
                Colors.white,
                Colors.black,
                Colors.red,
                Colors.yellow,
                Colors.blue,
                Colors.green,
                Colors.purple,
              ])
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _currentTextColor = color;
                    });
                  },
                  child: Container(
                    width: 28.w,
                    height: 28.w,
                    margin: EdgeInsets.symmetric(horizontal: 4.w),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                      border: Border.all(
                        color: _currentTextColor == color
                            ? Colors.white
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        // Background color palette (when hasBackground)
        if (_currentHasBackground) ...[
          SizedBox(height: 8.h),
          Text(
            'Background color',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 12.sp,
            ),
          ),
          SizedBox(height: 4.h),
          SizedBox(
            height: 36.h,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final color in _bgColors)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _currentBackgroundColor = color;
                      });
                    },
                    child: Container(
                      width: 28.w,
                      height: 28.w,
                      margin: EdgeInsets.symmetric(horizontal: 4.w),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color,
                        border: Border.all(
                          color: _currentBackgroundColor == color
                              ? Colors.white
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const Spacer(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: Icon(
                Icons.format_align_left,
                color: _currentTextAlign == TextAlign.left
                    ? Colors.white
                    : Colors.white54,
              ),
              onPressed: () {
                setState(() {
                  _currentTextAlign = TextAlign.left;
                });
              },
            ),
            IconButton(
              icon: Icon(
                Icons.format_align_center,
                color: _currentTextAlign == TextAlign.center
                    ? Colors.white
                    : Colors.white54,
              ),
              onPressed: () {
                setState(() {
                  _currentTextAlign = TextAlign.center;
                });
              },
            ),
            IconButton(
              icon: Icon(
                Icons.format_align_right,
                color: _currentTextAlign == TextAlign.right
                    ? Colors.white
                    : Colors.white54,
              ),
              onPressed: () {
                setState(() {
                  _currentTextAlign = TextAlign.right;
                });
              },
            ),
            IconButton(
              icon: Icon(
                Icons.format_color_fill,
                color: _currentHasBackground ? Colors.white : Colors.white54,
              ),
              onPressed: () {
                setState(() {
                  _currentHasBackground = !_currentHasBackground;
                });
              },
            ),
            Expanded(
              child: Slider(
                value: _currentFontSize,
                min: 14,
                max: 32,
                activeColor: Colors.white,
                inactiveColor: Colors.white24,
                onChanged: (v) {
                  setState(() {
                    _currentFontSize = v;
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
