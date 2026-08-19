import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BankAccountsPaginationShimmer extends StatefulWidget {
  const BankAccountsPaginationShimmer({super.key});

  @override
  State<BankAccountsPaginationShimmer> createState() =>
      _BankAccountsPaginationShimmerState();
}

class _BankAccountsPaginationShimmerState
    extends State<BankAccountsPaginationShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 12.h),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          final value = (_controller.value * 3) - 1;

          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) {
              return LinearGradient(
                begin: Alignment(value - 1, 0),
                end: Alignment(value, 0),
                colors: const [
                  Color(0xff202020),
                  Color(0xff414141),
                  Color(0xff202020),
                ],
              ).createShader(bounds);
            },
            child: Center(
              child: Container(
                width: 90.w,
                height: 18.h,
                decoration: BoxDecoration(
                  color: const Color(0xff292929),
                  borderRadius: BorderRadius.circular(6.r),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
