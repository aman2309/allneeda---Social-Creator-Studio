import 'package:flutter/material.dart';

import 'themed_loader.dart';

/// Loading indicator widget - uses [ThemedLoader] for consistent theming.
@Deprecated('Use ThemedLoader directly for new code')
class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({
    super.key,
    this.size,
    this.color,
    this.useLightColor = false,
  });

  final double? size;
  final Color? color;
  final bool useLightColor;

  @override
  Widget build(BuildContext context) {
    return ThemedLoader(
      size: size,
      color: color,
      useLightColor: useLightColor,
    );
  }
}

