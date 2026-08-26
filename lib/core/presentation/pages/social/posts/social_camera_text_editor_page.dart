// import 'dart:ui' show ImageFilter;
//
// import 'package:camera/camera.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';
//
// /// Instagram-style full-screen text editor with camera live view background.
// /// Opened when the user taps the "Aa" (text) button while in Photo mode.
// /// Returns a [SocialTextOverlayItem] via Navigator.pop when "Done" is tapped.
// class SocialCameraTextEditorPage extends StatefulWidget {
//   const SocialCameraTextEditorPage({
//     super.key,
//     this.cameraController,
//     this.item,
//   });
//
//   /// Live camera controller used as background. Falls back to black if null.
//   final CameraController? cameraController;
//
//   /// Pre-existing overlay item to edit (null for a new overlay).
//   final SocialTextOverlayItem? item;
//
//   @override
//   State<SocialCameraTextEditorPage> createState() =>
//       _SocialCameraTextEditorPageState();
// }
//
// // ─── Font style descriptor ────────────────────────────────────────────────────
//
// class _FontStyleOption {
//   const _FontStyleOption({
//     required this.label,
//     required this.textStyle,
//     required this.fontWeight,
//     required this.fontStyle,
//     required this.isUppercase,
//   });
//
//   final String label;
//   final TextStyle textStyle;
//   final FontWeight fontWeight;
//   final FontStyle fontStyle;
//   final bool isUppercase;
// }
//
// // ─── Page state ───────────────────────────────────────────────────────────────
//
// class _SocialCameraTextEditorPageState
//     extends State<SocialCameraTextEditorPage> {
//   late final TextEditingController _textController;
//   final FocusNode _focusNode = FocusNode();
//
//   late Color _textColor;
//   late TextAlign _textAlign;
//   late bool _hasTextBackground;
//   late Color _textBgColor;
//   late double _fontSize;
//   late int _selectedFontIndex;
//
//   bool _showColorPalette = false;
//
//   // 0 = white text, 1 = black text, 2 = white text + semi-transparent bg
//   int _textColorModeIndex = 0;
//
//   static const List<Color> _colorPalette = [
//     Colors.white,
//     Colors.black,
//     Color(0xFFFF6B6B),
//     Color(0xFFFFD93D),
//     Color(0xFF6BCB77),
//     Color(0xFF4D96FF),
//     Color(0xFFFF6BFF),
//     Color(0xFFFF9F43),
//     Color(0xFF00D2D3),
//   ];
//
//   late final List<_FontStyleOption> _fontStyles;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _fontStyles = [
//       _FontStyleOption(
//         label: 'Aa',
//         textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w400),
//         fontWeight: FontWeight.w400,
//         fontStyle: FontStyle.normal,
//         isUppercase: false,
//       ),
//       _FontStyleOption(
//         label: 'Aa',
//         textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w700),
//         fontWeight: FontWeight.w700,
//         fontStyle: FontStyle.normal,
//         isUppercase: false,
//       ),
//       _FontStyleOption(
//         label: 'Aa',
//         textStyle: GoogleFonts.dancingScript(fontWeight: FontWeight.w600),
//         fontWeight: FontWeight.w600,
//         fontStyle: FontStyle.normal,
//         isUppercase: false,
//       ),
//       _FontStyleOption(
//         label: 'AA',
//         textStyle: GoogleFonts.oswald(fontWeight: FontWeight.w600),
//         fontWeight: FontWeight.w600,
//         fontStyle: FontStyle.normal,
//         isUppercase: true,
//       ),
//       _FontStyleOption(
//         label: 'Aa',
//         textStyle: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w500),
//         fontWeight: FontWeight.w500,
//         fontStyle: FontStyle.normal,
//         isUppercase: false,
//       ),
//       _FontStyleOption(
//         label: 'Aa',
//         textStyle: GoogleFonts.raleway(fontWeight: FontWeight.w300),
//         fontWeight: FontWeight.w300,
//         fontStyle: FontStyle.normal,
//         isUppercase: false,
//       ),
//       _FontStyleOption(
//         label: 'Aa',
//         textStyle: GoogleFonts.poppins(fontStyle: FontStyle.italic),
//         fontWeight: FontWeight.w400,
//         fontStyle: FontStyle.italic,
//         isUppercase: false,
//       ),
//     ];
//
//     // Seed from existing item or defaults
//     final item = widget.item;
//     _textController = TextEditingController(text: item?.text ?? '');
//     _textColor = item?.color ?? Colors.white;
//     _textAlign = item?.alignment ?? TextAlign.center;
//     _hasTextBackground = item?.hasBackground ?? false;
//     _textBgColor = item?.backgroundColor ?? Colors.black.withOpacity(0.6);
//     _fontSize = item?.fontSize ?? 28;
//     _selectedFontIndex = 0;
//
//     // Auto-open keyboard
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _focusNode.requestFocus();
//     });
//   }
//
//   @override
//   void dispose() {
//     _textController.dispose();
//     _focusNode.dispose();
//     super.dispose();
//   }
//
//   // ─── Helpers ─────────────────────────────────────────────────────────────
//
//   void _cycleTextColorMode() {
//     setState(() {
//       _textColorModeIndex = (_textColorModeIndex + 1) % 3;
//       switch (_textColorModeIndex) {
//         case 0:
//           _textColor = Colors.white;
//           _hasTextBackground = false;
//           break;
//         case 1:
//           _textColor = Colors.black;
//           _hasTextBackground = false;
//           break;
//         case 2:
//           _textColor = Colors.white;
//           _hasTextBackground = true;
//           break;
//       }
//     });
//   }
//
//   void _onDone() {
//     final text = _textController.text.trim();
//     if (text.isEmpty) {
//       Navigator.of(context).pop();
//       return;
//     }
//
//     final font = _fontStyles[_selectedFontIndex];
//     final displayText = font.isUppercase ? text.toUpperCase() : text;
//
//     final result = SocialTextOverlayItem(
//       id: widget.item?.id ??
//           DateTime.now().millisecondsSinceEpoch.toString(),
//       text: displayText,
//       position: widget.item?.position ?? const Offset(24, 200),
//       color: _textColor,
//       alignment: _textAlign,
//       hasBackground: _hasTextBackground,
//       fontSize: _fontSize,
//       backgroundColor: _hasTextBackground ? _textBgColor : null,
//       fontWeight: font.fontWeight,
//       fontStyle: font.fontStyle,
//       isUppercase: font.isUppercase,
//     );
//
//     Navigator.of(context).pop(result);
//   }
//
//   TextStyle get _activeTextStyle {
//     return _fontStyles[_selectedFontIndex].textStyle.copyWith(
//           color: _textColor,
//           fontSize: _fontSize.sp,
//         );
//   }
//
//   // ─── Build ───────────────────────────────────────────────────────────────
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       resizeToAvoidBottomInset: true,
//       body: Stack(
//         fit: StackFit.expand,
//         children: [
//           // Camera live view background
//           _buildCameraBackground(),
//
//           // Dark semi-transparent scrim over camera/image for text legibility
//           Positioned.fill(
//             child: ColoredBox(color: Colors.black.withOpacity(0.42)),
//           ),
//
//           // Main content
//           SafeArea(
//             child: Column(
//               children: [
//                 _buildTopBar(),
//                 Expanded(
//                   child: GestureDetector(
//                     behavior: HitTestBehavior.opaque,
//                     onTap: () => _focusNode.requestFocus(),
//                     child: Stack(
//                       children: [
//                         _buildSizeSlider(),
//                         Center(
//                           child: Padding(
//                             padding: EdgeInsets.symmetric(horizontal: 56.w),
//                             child: _buildTextField(),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 _buildBottomControls(),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildCameraBackground() {
//     final ctrl = widget.cameraController;
//     if (ctrl != null && ctrl.value.isInitialized) {
//       return ClipRect(
//         child: FittedBox(
//           fit: BoxFit.cover,
//           child: SizedBox(
//             width: ctrl.value.previewSize?.height ?? 1080,
//             height: ctrl.value.previewSize?.width ?? 1920,
//             child: CameraPreview(ctrl),
//           ),
//         ),
//       );
//     }
//     return Container(color: Colors.black);
//   }
//
//   Widget _buildTopBar() {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
//       child: Row(
//         children: [
//           GestureDetector(
//             onTap: () => Navigator.of(context).pop(),
//             child: Container(
//               width: 40.w,
//               height: 40.w,
//               alignment: Alignment.center,
//               child: const Icon(Icons.close, color: Colors.white, size: 24),
//             ),
//           ),
//           const Spacer(),
//           GestureDetector(
//             onTap: _onDone,
//             child: Padding(
//               padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
//               child: Text(
//                 'Done',
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 17.sp,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTextField() {
//     return IntrinsicHeight(
//       child: Container(
//         constraints: BoxConstraints(minWidth: 60.w),
//         padding: _hasTextBackground
//             ? EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h)
//             : EdgeInsets.zero,
//         decoration: BoxDecoration(
//           color: _hasTextBackground ? _textBgColor : Colors.transparent,
//           borderRadius: BorderRadius.circular(8.r),
//         ),
//         child: TextField(
//           controller: _textController,
//           focusNode: _focusNode,
//           autofocus: true,
//           onChanged: (_) => setState(() {}),
//           maxLines: null,
//           textAlign: _textAlign,
//           style: _activeTextStyle,
//           cursorColor: _textColor,
//           decoration: InputDecoration(
//             hintText: 'Type a message',
//             hintStyle: _activeTextStyle.copyWith(
//               color: Colors.white.withOpacity(0.55),
//             ),
//             border: InputBorder.none,
//             enabledBorder: InputBorder.none,
//             focusedBorder: InputBorder.none,
//             disabledBorder: InputBorder.none,
//             errorBorder: InputBorder.none,
//             focusedErrorBorder: InputBorder.none,
//             contentPadding: EdgeInsets.zero,
//             isDense: true,
//             filled: false,
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSizeSlider() {
//     return Positioned(
//       left: 8.w,
//       top: 0,
//       bottom: 0,
//       child: Center(
//         child: SizedBox(
//           height: 200.h,
//           child: RotatedBox(
//             quarterTurns: 3,
//             child: SliderTheme(
//               data: SliderThemeData(
//                 trackHeight: 3,
//                 thumbColor: Colors.white,
//                 activeTrackColor: Colors.white,
//                 inactiveTrackColor: Colors.white38,
//                 overlayShape: SliderComponentShape.noOverlay,
//                 thumbShape:
//                     const RoundSliderThumbShape(enabledThumbRadius: 8),
//               ),
//               child: Slider(
//                 value: _fontSize,
//                 min: 16,
//                 max: 56,
//                 onChanged: (v) => setState(() => _fontSize = v),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildBottomControls() {
//     return ClipRect(
//       child: BackdropFilter(
//         filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
//         child: Container(
//           width: double.infinity,
//           decoration: BoxDecoration(
//             color: Colors.black.withOpacity(0.42),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               _showColorPalette ? _buildColorPalette() : _buildFontStyleRow(),
//               Container(
//                 height: 1,
//                 margin: EdgeInsets.symmetric(horizontal: 12.w),
//                 color: Colors.white.withOpacity(0.12),
//               ),
//               _buildToolbar(),
//               SizedBox(height: 4.h),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildToolbar() {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 10.h),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//         children: [
//           _buildFontSizeAaChip(),
//           _ToolbarBtn(
//             onTap: () =>
//                 setState(() => _showColorPalette = !_showColorPalette),
//             child: _ColorWheelIcon(size: 26.w),
//           ),
//           _ToolbarBtn(
//             onTap: () => setState(() => _textAlign = TextAlign.left),
//             isActive: _textAlign == TextAlign.left,
//             child: Icon(
//               Icons.format_align_left,
//               color: _textAlign == TextAlign.left
//                   ? Colors.white
//                   : Colors.white54,
//               size: 22.sp,
//             ),
//           ),
//           _ToolbarBtn(
//             onTap: () => setState(() => _textAlign = TextAlign.center),
//             isActive: _textAlign == TextAlign.center,
//             child: Icon(
//               Icons.format_align_center,
//               color: _textAlign == TextAlign.center
//                   ? Colors.white
//                   : Colors.white54,
//               size: 22.sp,
//             ),
//           ),
//           _ToolbarBtn(
//             onTap: () => setState(() => _textAlign = TextAlign.right),
//             isActive: _textAlign == TextAlign.right,
//             child: Icon(
//               Icons.format_align_right,
//               color: _textAlign == TextAlign.right
//                   ? Colors.white
//                   : Colors.white54,
//               size: 22.sp,
//             ),
//           ),
//           _buildTextBackgroundChip(),
//           _buildTextEffectsChip(),
//         ],
//       ),
//     );
//   }
//
//   /// Instagram-style: “Aa” on a slightly lighter rounded square (size reset).
//   Widget _buildFontSizeAaChip() {
//     return GestureDetector(
//       onTap: () => setState(() => _fontSize = 28),
//       child: Container(
//         padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
//         decoration: BoxDecoration(
//           color: Colors.white24,
//           borderRadius: BorderRadius.circular(14.r),
//         ),
//         child: Text(
//           'Aa',
//           style: TextStyle(
//             color: Colors.white,
//             fontSize: 18.sp,
//             fontWeight: FontWeight.w800,
//           ),
//         ),
//       ),
//     );
//   }
//
//   /// White rounded square with black “A” when highlight is on (matches reference).
//   Widget _buildTextBackgroundChip() {
//     return GestureDetector(
//       onTap: () => setState(() => _hasTextBackground = !_hasTextBackground),
//       child: Container(
//         width: 38.w,
//         height: 38.w,
//         alignment: Alignment.center,
//         decoration: BoxDecoration(
//           color: _hasTextBackground ? Colors.white : Colors.white12,
//           borderRadius: BorderRadius.circular(14.r),
//         ),
//         child: Text(
//           'A',
//           style: TextStyle(
//             color: _hasTextBackground ? Colors.black : Colors.white,
//             fontSize: 20.sp,
//             fontWeight: FontWeight.w800,
//           ),
//         ),
//       ),
//     );
//   }
//
//   /// “A+” style control — cycles text color / contrast presets (was separate mode icon).
//   Widget _buildTextEffectsChip() {
//     return GestureDetector(
//       onTap: _cycleTextColorMode,
//       child: SizedBox(
//         width: 38.w,
//         height: 38.w,
//         child: Stack(
//           clipBehavior: Clip.none,
//           alignment: Alignment.center,
//           children: [
//             Text(
//               'A',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 22.sp,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//             Positioned(
//               right: 0,
//               top: 0,
//               child: Text(
//                 '+',
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 12.sp,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildColorPalette() {
//     return SizedBox(
//       height: 56.h,
//       child: ListView.separated(
//         scrollDirection: Axis.horizontal,
//         padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
//         itemCount: _colorPalette.length,
//         separatorBuilder: (_, __) => SizedBox(width: 10.w),
//         itemBuilder: (_, i) {
//           final c = _colorPalette[i];
//           final isSelected = _textColor == c;
//           return GestureDetector(
//             onTap: () {
//               setState(() {
//                 _textColor = c;
//                 _showColorPalette = false;
//               });
//             },
//             child: Container(
//               width: 32.w,
//               height: 32.w,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: c,
//                 border: Border.all(
//                   color: isSelected ? Colors.white : Colors.white38,
//                   width: isSelected ? 2.5 : 1,
//                 ),
//               ),
//               child: isSelected
//                   ? Icon(
//                       Icons.check,
//                       color: c == Colors.white ? Colors.black : Colors.white,
//                       size: 16.sp,
//                     )
//                   : null,
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _buildFontStyleRow() {
//     return SizedBox(
//       height: 56.h,
//       child: ListView.separated(
//         scrollDirection: Axis.horizontal,
//         padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
//         itemCount: _fontStyles.length,
//         separatorBuilder: (_, __) => SizedBox(width: 8.w),
//         itemBuilder: (_, i) {
//           final f = _fontStyles[i];
//           final isSelected = _selectedFontIndex == i;
//           return GestureDetector(
//             onTap: () => setState(() => _selectedFontIndex = i),
//             child: AnimatedContainer(
//               duration: const Duration(milliseconds: 150),
//               width: 46.w,
//               height: 46.w,
//               alignment: Alignment.center,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(14.r),
//                 color: isSelected ? Colors.white : Colors.white24,
//               ),
//               child: Text(
//                 f.label,
//                 style: f.textStyle.copyWith(
//                   color: isSelected ? Colors.black : Colors.white,
//                   fontSize: 15.sp,
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
//
// // ─── Reusable sub-widgets ─────────────────────────────────────────────────────
//
// class _ToolbarBtn extends StatelessWidget {
//   const _ToolbarBtn({
//     required this.onTap,
//     required this.child,
//     this.isActive = false,
//   });
//
//   final VoidCallback onTap;
//   final Widget child;
//   final bool isActive;
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: 36.w,
//         height: 36.w,
//         alignment: Alignment.center,
//         decoration: BoxDecoration(
//           color: isActive ? Colors.white24 : Colors.transparent,
//           borderRadius: BorderRadius.circular(8.r),
//         ),
//         child: child,
//       ),
//     );
//   }
// }
//
// class _ColorWheelIcon extends StatelessWidget {
//   const _ColorWheelIcon({required this.size});
//   final double size;
//
//   @override
//   Widget build(BuildContext context) {
//     return CustomPaint(
//       size: Size(size, size),
//       painter: _ColorWheelPainter(),
//     );
//   }
// }
//
// class _ColorWheelPainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     final center = Offset(size.width / 2, size.height / 2);
//     final radius = size.width / 2;
//
//     const colors = [
//       Color(0xFFFF0000),
//       Color(0xFFFF7F00),
//       Color(0xFFFFFF00),
//       Color(0xFF00FF00),
//       Color(0xFF0000FF),
//       Color(0xFF8B00FF),
//       Color(0xFFFF0000),
//     ];
//
//     final paint = Paint()
//       ..shader = SweepGradient(colors: colors).createShader(
//         Rect.fromCircle(center: center, radius: radius),
//       )
//       ..style = PaintingStyle.fill;
//
//     canvas.drawCircle(center, radius, paint);
//     canvas.drawCircle(
//       center,
//       radius * 0.35,
//       Paint()..color = Colors.white.withOpacity(0.9),
//     );
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }

import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';

/// Instagram-style full-screen text editor with camera live view background.
/// Opened when the user taps the "Aa" (text) button while in Photo mode.
/// Returns a [SocialTextOverlayItem] via Navigator.pop when "Done" is tapped.
class SocialCameraTextEditorPage extends StatefulWidget {
  const SocialCameraTextEditorPage({
    super.key,
    this.cameraController,
    this.item,
    this.backgroundMediaPath,
    this.backgroundColor,
  });

  /// Live camera controller used as background. Falls back to black if null.
  final CameraController? cameraController;

  /// Pre-existing overlay item to edit (null for a new overlay).
  final SocialTextOverlayItem? item;

  /// Optional selected media path shown behind the editor when camera preview
  /// is unavailable (e.g. create-post flow).
  final String? backgroundMediaPath;

  /// Solid background for audio posts when no image/video thumbnail is available.
  final Color? backgroundColor;

  @override
  State<SocialCameraTextEditorPage> createState() =>
      _SocialCameraTextEditorPageState();
}

// ─── Font style descriptor ────────────────────────────────────────────────────

class _FontStyleOption {
  const _FontStyleOption({
    required this.label,
    required this.textStyle,
    required this.fontWeight,
    required this.fontStyle,
    required this.isUppercase,
    required this.overlayFontFamily,
  });

  final String label;
  final TextStyle textStyle;
  final FontWeight fontWeight;
  final FontStyle fontStyle;
  final bool isUppercase;
  final SocialOverlayFontFamily overlayFontFamily;
}

// ─── Page state ───────────────────────────────────────────────────────────────

class _SocialCameraTextEditorPageState
    extends State<SocialCameraTextEditorPage> {
  late final TextEditingController _textController;
  final FocusNode _focusNode = FocusNode();

  late Color _textColor;
  late TextAlign _textAlign;
  late bool _hasTextBackground;
  late Color _textBgColor;
  late double _fontSize;
  late int _selectedFontIndex;

  bool _showColorPalette = false;

  // 0 = white text, 1 = black text, 2 = white text + semi-transparent bg
  int _textColorModeIndex = 0;

  static const List<Color> _colorPalette = [
    Colors.white,
    Colors.black,
    Color(0xFFFF6B6B),
    Color(0xFFFFD93D),
    Color(0xFF6BCB77),
    Color(0xFF4D96FF),
    Color(0xFFFF6BFF),
    Color(0xFFFF9F43),
    Color(0xFF00D2D3),
  ];

  late final List<_FontStyleOption> _fontStyles;

  @override
  void initState() {
    super.initState();

    _fontStyles = [
      _FontStyleOption(
        label: 'Aa',
        textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w400),
        fontWeight: FontWeight.w400,
        fontStyle: FontStyle.normal,
        isUppercase: false,
        overlayFontFamily: SocialOverlayFontFamily.poppins,
      ),
      _FontStyleOption(
        label: 'Aa',
        textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        fontWeight: FontWeight.w700,
        fontStyle: FontStyle.normal,
        isUppercase: false,
        overlayFontFamily: SocialOverlayFontFamily.poppins,
      ),
      _FontStyleOption(
        label: 'Aa',
        textStyle: GoogleFonts.dancingScript(fontWeight: FontWeight.w600),
        fontWeight: FontWeight.w600,
        fontStyle: FontStyle.normal,
        isUppercase: false,
        overlayFontFamily: SocialOverlayFontFamily.dancingScript,
      ),
      _FontStyleOption(
        label: 'AA',
        textStyle: GoogleFonts.oswald(fontWeight: FontWeight.w600),
        fontWeight: FontWeight.w600,
        fontStyle: FontStyle.normal,
        isUppercase: true,
        overlayFontFamily: SocialOverlayFontFamily.oswald,
      ),
      _FontStyleOption(
        label: 'Aa',
        textStyle: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w500),
        fontWeight: FontWeight.w500,
        fontStyle: FontStyle.normal,
        isUppercase: false,
        overlayFontFamily: SocialOverlayFontFamily.playfairDisplay,
      ),
      _FontStyleOption(
        label: 'Aa',
        textStyle: GoogleFonts.raleway(fontWeight: FontWeight.w300),
        fontWeight: FontWeight.w300,
        fontStyle: FontStyle.normal,
        isUppercase: false,
        overlayFontFamily: SocialOverlayFontFamily.raleway,
      ),
      _FontStyleOption(
        label: 'Aa',
        textStyle: GoogleFonts.poppins(fontStyle: FontStyle.italic),
        fontWeight: FontWeight.w400,
        fontStyle: FontStyle.italic,
        isUppercase: false,
        overlayFontFamily: SocialOverlayFontFamily.poppins,
      ),
    ];

    // Seed from existing item or defaults
    final item = widget.item;
    _textController = TextEditingController(text: item?.text ?? '');
    _textColor = item?.color ?? Colors.white;
    _textAlign = item?.alignment ?? TextAlign.center;
    _hasTextBackground = item?.hasBackground ?? false;
    _textBgColor = item?.backgroundColor ?? Colors.black.withValues(alpha: 0.6);
    _fontSize = item?.fontSize ?? 28;
    _selectedFontIndex = _fontIndexMatchingItem(item);

    // Auto-open keyboard
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  /// When re-opening the editor, pick the font chip that best matches [item].
  int _fontIndexMatchingItem(SocialTextOverlayItem? item) {
    if (item == null) return 0;
    final family = item.overlayFontFamily;
    var best = 0;
    for (var i = 0; i < _fontStyles.length; i++) {
      final o = _fontStyles[i];
      if (o.overlayFontFamily != family) continue;
      if (family != SocialOverlayFontFamily.poppins) return i;
      if (o.fontWeight == item.fontWeight && o.fontStyle == item.fontStyle) {
        return i;
      }
      best = i;
    }
    return best;
  }

  void _cycleTextColorMode() {
    setState(() {
      _textColorModeIndex = (_textColorModeIndex + 1) % 3;
      switch (_textColorModeIndex) {
        case 0:
          _textColor = Colors.white;
          _hasTextBackground = false;
          break;
        case 1:
          _textColor = Colors.black;
          _hasTextBackground = false;
          break;
        case 2:
          _textColor = Colors.white;
          _hasTextBackground = true;
          break;
      }
    });
  }

  void _onDone() {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      Navigator.of(context).pop();
      return;
    }

    final font = _fontStyles[_selectedFontIndex];
    final displayText = font.isUppercase ? text.toUpperCase() : text;
    final canvasSize = SocialTextOverlayItem.overlayCanvasSize(context);
    final maxTextWidth = SocialTextOverlayItem.overlayMaxTextWidth(
      canvasSize,
      horizontalInset: 56.w * 2,
    );
    final computedPosition = SocialTextOverlayItem.computeCenteredPosition(
      canvasSize: canvasSize,
      text: displayText,
      textStyle: _activeTextStyle,
      hasBackground: _hasTextBackground,
      alignment: _textAlign,
      textDirection: Directionality.of(context),
      maxTextWidth: maxTextWidth,
    );
    final existing = widget.item;
    final position = existing == null
        ? computedPosition
        : existing.alignment != _textAlign
        ? Offset(computedPosition.dx, existing.position.dy)
        : existing.position;

    final preview = widget.cameraController?.value.previewSize;
    final contentSize =
        preview != null && preview.width > 0 && preview.height > 0
        ? Size(preview.height.toDouble(), preview.width.toDouble())
        : MediaQuery.sizeOf(context);

    final result =
        SocialTextOverlayItem(
          id:
              widget.item?.id ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          text: displayText,
          position: position,
          color: _textColor,
          alignment: _textAlign,
          hasBackground: _hasTextBackground,
          fontSize: _fontSize,
          backgroundColor: _hasTextBackground ? _textBgColor : null,
          fontWeight: font.fontWeight,
          fontStyle: font.fontStyle,
          isUppercase: font.isUppercase,
          overlayFontFamily: font.overlayFontFamily,
          originalCanvasSize: widget.item?.originalCanvasSize ?? canvasSize,
        ).withNormalizedPlacement(
          context: context,
          contentSize: contentSize,
          topLeftInSafeArea: position,
        );

    Navigator.of(context).pop(result);
  }

  TextStyle get _activeTextStyle {
    return _fontStyles[_selectedFontIndex].textStyle.copyWith(
      color: _textColor,
      fontSize: _fontSize.sp,
    );
  }

  /// Horizontal placement of the text field row so toolbar alignment matches preview.
  Alignment _editorTextAreaAlignment() {
    final dir = Directionality.of(context);
    switch (_textAlign) {
      case TextAlign.left:
        return Alignment.centerLeft;
      case TextAlign.right:
        return Alignment.centerRight;
      case TextAlign.start:
        return dir == TextDirection.ltr
            ? Alignment.centerLeft
            : Alignment.centerRight;
      case TextAlign.end:
        return dir == TextDirection.ltr
            ? Alignment.centerRight
            : Alignment.centerLeft;
      case TextAlign.center:
      case TextAlign.justify:
        return Alignment.center;
    }
  }

  // ─── Build ───────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera live view background
          _buildCameraBackground(),

          // Dark semi-transparent scrim over camera/image for text legibility
          Positioned.fill(
            child: ColoredBox(color: Colors.black.withValues(alpha: 0.42)),
          ),

          // Main content
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _focusNode.requestFocus(),
                    child: Stack(
                      children: [
                        _buildSizeSlider(),
                        Align(
                          alignment: _editorTextAreaAlignment(),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 56.w),
                            child: _buildTextField(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _buildBottomControls(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraBackground() {
    final solidBg = widget.backgroundColor;
    if (solidBg != null) {
      return ColoredBox(color: solidBg);
    }

    final ctrl = widget.cameraController;
    if (ctrl != null && ctrl.value.isInitialized) {
      return ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: ctrl.value.previewSize?.height ?? 1080,
            height: ctrl.value.previewSize?.width ?? 1920,
            child: CameraPreview(ctrl),
          ),
        ),
      );
    }

    final path = widget.backgroundMediaPath;
    if (path != null && path.isNotEmpty) {
      if (path.startsWith('http')) {
        return SizedBox.expand(
          child: Image.network(
            path,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: Colors.black),
          ),
        );
      }

      if (path.startsWith('assets/')) {
        return SizedBox.expand(
          child: Image.asset(
            path,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: Colors.black),
          ),
        );
      }

      return SizedBox.expand(
        child: Image.file(
          File(path),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(color: Colors.black),
        ),
      );
    }

    return Container(color: Colors.black);
  }

  Widget _buildTopBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 40.w,
              height: 40.w,
              alignment: Alignment.center,
              child: const Icon(Icons.close, color: Colors.white, size: 24),
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: _onDone,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Text(
                'Done',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField() {
    final canvasSize = SocialTextOverlayItem.overlayCanvasSize(context);
    final maxTextWidth = SocialTextOverlayItem.overlayMaxTextWidth(
      canvasSize,
      horizontalInset: 56.w * 2,
    );

    return IntrinsicHeight(
      child: Container(
        constraints: BoxConstraints(minWidth: 60.w, maxWidth: maxTextWidth),
        padding: _hasTextBackground
            ? EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h)
            : EdgeInsets.zero,
        decoration: BoxDecoration(
          color: _hasTextBackground ? _textBgColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: TextField(
          controller: _textController,
          focusNode: _focusNode,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          maxLines: null,
          textAlign: _textAlign,
          style: _activeTextStyle,
          cursorColor: _textColor,
          decoration: InputDecoration(
            hintText: 'Type a message',
            hintStyle: _activeTextStyle.copyWith(
              color: Colors.white.withValues(alpha: 0.55),
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            isDense: true,
            filled: false,
          ),
        ),
      ),
    );
  }

  Widget _buildSizeSlider() {
    return Positioned(
      left: 8.w,
      top: 0,
      bottom: 0,
      child: Center(
        child: SizedBox(
          height: 200.h,
          child: RotatedBox(
            quarterTurns: 3,
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 3,
                thumbColor: Colors.white,
                activeTrackColor: Colors.white,
                inactiveTrackColor: Colors.white38,
                overlayShape: SliderComponentShape.noOverlay,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
              ),
              child: Slider(
                value: _fontSize,
                min: 16,
                max: 56,
                onChanged: (v) => setState(() => _fontSize = v),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.42),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _showColorPalette ? _buildColorPalette() : _buildFontStyleRow(),
              Container(
                height: 1,
                margin: EdgeInsets.symmetric(horizontal: 12.w),
                color: Colors.white.withValues(alpha: 0.12),
              ),
              _buildToolbar(),
              SizedBox(height: 4.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToolbar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildFontSizeAaChip(),
          _ToolbarBtn(
            onTap: () => setState(() => _showColorPalette = !_showColorPalette),
            child: _ColorWheelIcon(size: 26.w),
          ),
          _ToolbarBtn(
            onTap: () => setState(() => _textAlign = TextAlign.left),
            isActive: _textAlign == TextAlign.left,
            child: Icon(
              Icons.format_align_left,
              color: _textAlign == TextAlign.left
                  ? Colors.white
                  : Colors.white54,
              size: 22.sp,
            ),
          ),
          _ToolbarBtn(
            onTap: () => setState(() => _textAlign = TextAlign.center),
            isActive: _textAlign == TextAlign.center,
            child: Icon(
              Icons.format_align_center,
              color: _textAlign == TextAlign.center
                  ? Colors.white
                  : Colors.white54,
              size: 22.sp,
            ),
          ),
          _ToolbarBtn(
            onTap: () => setState(() => _textAlign = TextAlign.right),
            isActive: _textAlign == TextAlign.right,
            child: Icon(
              Icons.format_align_right,
              color: _textAlign == TextAlign.right
                  ? Colors.white
                  : Colors.white54,
              size: 22.sp,
            ),
          ),
          _buildTextBackgroundChip(),
          _buildTextEffectsChip(),
        ],
      ),
    );
  }

  /// Instagram-style: “Aa” on a slightly lighter rounded square (size reset).
  Widget _buildFontSizeAaChip() {
    return GestureDetector(
      onTap: () => setState(() => _fontSize = 28),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.white24,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Text(
          'Aa',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  /// White rounded square with black “A” when highlight is on (matches reference).
  Widget _buildTextBackgroundChip() {
    return GestureDetector(
      onTap: () => setState(() => _hasTextBackground = !_hasTextBackground),
      child: Container(
        width: 38.w,
        height: 38.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _hasTextBackground ? Colors.white : Colors.white12,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Text(
          'A',
          style: TextStyle(
            color: _hasTextBackground ? Colors.black : Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  /// “A+” style control — cycles text color / contrast presets (was separate mode icon).
  Widget _buildTextEffectsChip() {
    return GestureDetector(
      onTap: _cycleTextColorMode,
      child: SizedBox(
        width: 38.w,
        height: 38.w,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Text(
              'A',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              child: Text(
                '+',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorPalette() {
    return SizedBox(
      height: 56.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        itemCount: _colorPalette.length,
        separatorBuilder: (_, __) => SizedBox(width: 10.w),
        itemBuilder: (_, i) {
          final c = _colorPalette[i];
          final isSelected = _textColor == c;
          return GestureDetector(
            onTap: () {
              setState(() {
                _textColor = c;
                _showColorPalette = false;
              });
            },
            child: Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c,
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.white38,
                  width: isSelected ? 2.5 : 1,
                ),
              ),
              child: isSelected
                  ? Icon(
                      Icons.check,
                      color: c == Colors.white ? Colors.black : Colors.white,
                      size: 16.sp,
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }

  Widget _buildFontStyleRow() {
    return SizedBox(
      height: 56.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        itemCount: _fontStyles.length,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (_, i) {
          final f = _fontStyles[i];
          final isSelected = _selectedFontIndex == i;
          return GestureDetector(
            onTap: () => setState(() => _selectedFontIndex = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 46.w,
              height: 46.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14.r),
                color: isSelected ? Colors.white : Colors.white24,
              ),
              child: Text(
                f.label,
                style: f.textStyle.copyWith(
                  color: isSelected ? Colors.black : Colors.white,
                  fontSize: 15.sp,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Reusable sub-widgets ─────────────────────────────────────────────────────

class _ToolbarBtn extends StatelessWidget {
  const _ToolbarBtn({
    required this.onTap,
    required this.child,
    this.isActive = false,
  });

  final VoidCallback onTap;
  final Widget child;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36.w,
        height: 36.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? Colors.white24 : Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: child,
      ),
    );
  }
}

class _ColorWheelIcon extends StatelessWidget {
  const _ColorWheelIcon({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size(size, size), painter: _ColorWheelPainter());
  }
}

class _ColorWheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    const colors = [
      Color(0xFFFF0000),
      Color(0xFFFF7F00),
      Color(0xFFFFFF00),
      Color(0xFF00FF00),
      Color(0xFF0000FF),
      Color(0xFF8B00FF),
      Color(0xFFFF0000),
    ];

    final paint = Paint()
      ..shader = SweepGradient(
        colors: colors,
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius, paint);
    canvas.drawCircle(
      center,
      radius * 0.35,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
