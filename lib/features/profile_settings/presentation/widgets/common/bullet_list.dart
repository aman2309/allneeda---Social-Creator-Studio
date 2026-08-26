import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// A single bullet entry: either a plain [body] line, or a bold [title]
/// followed by a [body] description.
class BulletItem {
  const BulletItem({this.title, required this.body});

  final String? title;
  final String body;
}

/// "• " prefixed list shared by the delete/deactivate warning pages.
class BulletList extends StatelessWidget {
  const BulletList({super.key, required this.items, this.spacing});

  final List<BulletItem> items;
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final item in items)
          Padding(
            padding: EdgeInsets.only(bottom: spacing ?? 8.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '• ',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                ),
                Expanded(
                  child: item.title == null
                      ? Text(
                          item.body,
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 13.sp,
                            color: Colors.white.withValues(alpha: 0.7),
                            height: 1.4,
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title!,
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                height: 1.4,
                              ),
                            ),
                            Text(
                              item.body,
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 13.sp,
                                color: Colors.white.withValues(alpha: 0.7),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
