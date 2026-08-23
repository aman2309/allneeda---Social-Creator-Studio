import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:mr_amani_customer_app/core/utils/url_util.dart';

import '../themes/app_colors.dart';

/// A circular avatar that shows either a network image or user initials
/// with a gradient background when no image is available.
class UserInitialsAvatar extends StatelessWidget {
  const UserInitialsAvatar({
    super.key,
    this.firstName,
    this.lastName,
    required this.size,
    this.imageUrl,
    this.heroTag,
  });

  final String? firstName;
  final String? lastName;
  final double size;
  final String? imageUrl;

  /// When set, wraps the avatar in a [Hero]. Must be unique in the subtree.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final fixedUrl = UrlUtil.fixDigitalOceanUrl(imageUrl);
    final hasValidImage = fixedUrl.isNotEmpty && fixedUrl.startsWith('http');

    if (hasValidImage) {
      final avatar = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
          ),
          shape: BoxShape.circle,
        ),
        child: Padding(
          padding: EdgeInsets.all(size * 0.05),
          child: ClipOval(
            child: CachedNetworkImage(imageUrl: fixedUrl, fit: BoxFit.cover),
          ),
        ),
      );

      if (heroTag != null && heroTag!.isNotEmpty) {
        return Hero(tag: heroTag!, child: avatar);
      }
      return avatar;
    }
    return _buildInitialsPlaceholder();
  }

  Widget _buildInitialsPlaceholder() {
    final initials = _getInitials();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
        ),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: size * 0.4,
        ),
      ),
    );
  }

  String _getInitials() {
    final first = (firstName ?? '').trim();
    final last = (lastName ?? '').trim();
    if (first.isEmpty && last.isEmpty) return '?';
    final firstLetter = first.isNotEmpty ? first[0].toUpperCase() : '';
    final lastLetter = last.isNotEmpty ? last[0].toUpperCase() : '';
    return '$firstLetter$lastLetter'.trim();
  }
}
