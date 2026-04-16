import 'package:flutter/material.dart';

/// Represents a text overlay item on the camera preview
class SocialTextOverlayItem {
  const SocialTextOverlayItem({
    required this.id,
    required this.text,
    required this.position,
    required this.color,
    required this.alignment,
    required this.hasBackground,
    required this.fontSize,
    this.backgroundColor,
    this.fontWeight = FontWeight.w500,
    this.fontStyle = FontStyle.normal,
    this.isUppercase = false,
  });

  final String id;
  final String text;
  final Offset position;
  final Color color;
  final TextAlign alignment;
  final bool hasBackground;
  final double fontSize;

  /// Background color when hasBackground is true. Defaults to black with opacity.
  final Color? backgroundColor;

  /// Font weight (e.g. bold)
  final FontWeight fontWeight;

  /// Font style (e.g. italic)
  final FontStyle fontStyle;

  /// Whether to display text in uppercase
  final bool isUppercase;

  SocialTextOverlayItem copyWith({
    String? id,
    String? text,
    Offset? position,
    Color? color,
    TextAlign? alignment,
    bool? hasBackground,
    double? fontSize,
    Color? backgroundColor,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    bool? isUppercase,
  }) {
    return SocialTextOverlayItem(
      id: id ?? this.id,
      text: text ?? this.text,
      position: position ?? this.position,
      color: color ?? this.color,
      alignment: alignment ?? this.alignment,
      hasBackground: hasBackground ?? this.hasBackground,
      fontSize: fontSize ?? this.fontSize,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      fontWeight: fontWeight ?? this.fontWeight,
      fontStyle: fontStyle ?? this.fontStyle,
      isUppercase: isUppercase ?? this.isUppercase,
    );
  }

  /// Convert to JSON for API storage (hex colors)
  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'textColor': '#${color.value.toRadixString(16).padLeft(8, '0')}',
      'alignment': alignment == TextAlign.left
          ? 'left'
          : alignment == TextAlign.right
              ? 'right'
              : 'center',
      'hasBackground': hasBackground,
      'fontSize': fontSize,
      'fontWeight': fontWeight == FontWeight.w700 ? 'bold' : 'normal',
      'fontStyle': fontStyle == FontStyle.italic ? 'italic' : 'normal',
      'isUppercase': isUppercase,
      if (backgroundColor != null)
        'backgroundColor':
            '#${backgroundColor!.value.toRadixString(16).padLeft(8, '0')}',
    };
  }

  static SocialTextOverlayItem fromJson(Map<String, dynamic> json) {
    final textColor = _parseColor(json['textColor'] as String?) ?? Colors.white;
    final bgColor = _parseColor(json['backgroundColor'] as String?);
    return SocialTextOverlayItem(
      id: json['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      text: json['text'] as String? ?? '',
      position: const Offset(24, 200),
      color: textColor,
      alignment: _parseAlignment(json['alignment'] as String?),
      hasBackground: json['hasBackground'] as bool? ?? false,
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 18,
      backgroundColor: bgColor,
      fontWeight: json['fontWeight'] == 'bold' ? FontWeight.w700 : FontWeight.w500,
      fontStyle: json['fontStyle'] == 'italic' ? FontStyle.italic : FontStyle.normal,
      isUppercase: json['isUppercase'] as bool? ?? false,
    );
  }

  static Color? _parseColor(String? hex) {
    if (hex == null || hex.isEmpty) return null;
    final h = hex.startsWith('#') ? hex.substring(1) : hex;
    if (h.length == 6) return Color(int.parse('FF$h', radix: 16));
    if (h.length == 8) return Color(int.parse(h, radix: 16));
    return null;
  }

  static TextAlign _parseAlignment(String? a) {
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
