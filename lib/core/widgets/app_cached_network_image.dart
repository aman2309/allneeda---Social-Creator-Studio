import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:mr_amani_customer_app/core/utils/url_util.dart';

/// Wrapper around [CachedNetworkImage] using its built-in cache behaviour.
class AppCachedNetworkImage extends StatelessWidget {
  const AppCachedNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit,
    this.width,
    this.height,
    this.alignment = Alignment.center,
    this.borderRadius,
    this.errorWidget,
    this.placeholder,
  });

  final String imageUrl;
  final BoxFit? fit;
  final double? width;
  final double? height;
  final Alignment alignment;
  final BorderRadius? borderRadius;
  final Widget Function(BuildContext, String, dynamic)? errorWidget;
  final Widget Function(BuildContext, String)? placeholder;

  @override
  Widget build(BuildContext context) {
    final fixedUrl = UrlUtil.fixDigitalOceanUrl(imageUrl);
    final image = CachedNetworkImage(
      imageUrl: fixedUrl,
      width: width,
      height: height,
      fit: fit ?? BoxFit.cover,
      alignment: alignment,
      placeholder:
          placeholder ??
          (context, url) => Container(
            width: width,
            height: height,
            color: Colors.grey.shade800,
          ),
      errorWidget:
          errorWidget ??
          (context, url, error) => Container(
            width: width,
            height: height,
            color: Colors.grey.shade800,
            alignment: Alignment.center,
            child: const Icon(
              Icons.broken_image_outlined,
              color: Colors.white54,
              size: 18,
            ),
          ),
    );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: image);
    }

    return image;
  }
}
