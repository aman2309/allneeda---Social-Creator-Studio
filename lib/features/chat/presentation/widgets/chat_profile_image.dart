import 'package:flutter/material.dart';

import '../../../../core/widgets/app_cached_network_image.dart';

/// Displays the supplied user image and falls back to stable initials.
class ChatProfileImage extends StatelessWidget {
  const ChatProfileImage({
    super.key,
    required this.source,
    required this.displayName,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.backgroundColor = const Color(0xFF111111),
    this.textColor = Colors.white,
  });

  final String? source;
  final String displayName;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Color backgroundColor;
  final Color textColor;

  String get _initials {
    final words = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList(growable: false);
    if (words.isEmpty) return '?';
    if (words.length == 1) return words.first.characters.first.toUpperCase();
    return '${words.first.characters.first}${words.last.characters.first}'
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final imageSource = source?.trim() ?? '';
    Widget fallback() => Container(
      width: width,
      height: height,
      color: backgroundColor,
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          _initials,
          style: TextStyle(
            color: textColor,
            fontSize: ((width ?? height) ?? 48) * 0.34,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );

    Widget image;
    if (imageSource.startsWith('http://') ||
        imageSource.startsWith('https://')) {
      image = AppCachedNetworkImage(
        imageUrl: imageSource,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, __) => fallback(),
        errorWidget: (_, __, ___) => fallback(),
      );
    } else if (imageSource.isNotEmpty) {
      image = Image.asset(
        imageSource,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => fallback(),
      );
    } else {
      image = fallback();
    }

    final clipped = borderRadius == null
        ? image
        : ClipRRect(borderRadius: borderRadius!, child: image);
    return SizedBox(width: width, height: height, child: clipped);
  }
}
