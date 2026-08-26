import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Wraps [child] so its status bar renders transparent with light icons,
/// blending into a dark-themed screen instead of showing as an opaque bar.
class TransparentStatusBar extends StatelessWidget {
  const TransparentStatusBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: child,
    );
  }
}
