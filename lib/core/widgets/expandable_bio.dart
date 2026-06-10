import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../themes/app_typography.dart';

/// Expandable bio text that shows 2-3 lines initially with "show more" to expand.
/// Max 150 characters as per profile bio limit.
class ExpandableBio extends StatefulWidget {
  const ExpandableBio({
    super.key,
    required this.text,
    this.maxLines = 3,
    this.style,
    this.expandedStyle,
  });

  final String text;
  final int maxLines;
  final TextStyle? style;
  final TextStyle? expandedStyle;

  @override
  State<ExpandableBio> createState() => _ExpandableBioState();
}

class _ExpandableBioState extends State<ExpandableBio> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final style = widget.style ??
        AppTypography.bodySmall.copyWith(
          fontSize: 11.sp,
          color: Colors.white.withOpacity(0.6),
          height: 1.4,
        );
    final text = widget.text;
    final needsExpand = text.length > 80 || text.split('\n').length > widget.maxLines;

    if (!needsExpand) {
      return Text(text, style: style, maxLines: null);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: widget.expandedStyle ?? style,
          maxLines: _isExpanded ? null : widget.maxLines,
          overflow: _isExpanded ? null : TextOverflow.ellipsis,
        ),
          GestureDetector(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Padding(
              padding: EdgeInsets.only(top: 2.h),
              child: Text(
                _isExpanded ? 'show less' : 'show more',
                style: style.copyWith(
                  color: Colors.white.withOpacity(0.8),
                  fontWeight: FontWeight.w600,
                  fontSize: 11.sp,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
