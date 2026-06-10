import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Heart animation overlay - same style as live stream reactions.
/// Red heart icon floats up and fades when reel is liked.
class HeartAnimationWidget extends StatefulWidget {
  const HeartAnimationWidget({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<HeartAnimationWidget> createState() => _HeartAnimationWidgetState();
}

class _HeartAnimationWidgetState extends State<HeartAnimationWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<double> _yAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _opacityAnimation = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 1, curve: Curves.easeOut),
      ),
    );

    _yAnimation = Tween<double>(begin: 0, end: -150).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );

    _controller.forward().then((_) {
      if (mounted) widget.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Center(
            child: Transform.translate(
              offset: Offset(0, _yAnimation.value),
              child: Opacity(
                opacity: _opacityAnimation.value,
                child: Container(
                  padding: EdgeInsets.all(16.w),
                  child: Icon(
                    Icons.favorite,
                    color: Colors.red,
                    size: 64.w,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
