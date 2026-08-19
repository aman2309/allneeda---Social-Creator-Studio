import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BankCardsShimmer extends StatefulWidget {
  const BankCardsShimmer({super.key});

  @override
  State<BankCardsShimmer> createState() => _BankCardsShimmerState();
}

class _BankCardsShimmerState extends State<BankCardsShimmer>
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
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 30.h),
      children: [
        AnimatedBuilder(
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
              child: Column(
                children: [
                  // Top card illustration placeholder
                  Container(
                    height: 145.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xff181818),
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                  ),

                  SizedBox(height: 18.h),

                  // Add new card button placeholder
                  Container(
                    width: 175.w,
                    height: 42.h,
                    decoration: BoxDecoration(
                      color: const Color(0xff292929),
                      borderRadius: BorderRadius.circular(22.r),
                    ),
                  ),

                  SizedBox(height: 32.h),

                  // Card placeholders
                  ...List.generate(
                    3,
                    (index) => Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: _buildCardShimmer(),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCardShimmer() {
    return Container(
      width: double.infinity,
      height: 102.h,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xff181818),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xff2B2B2B), width: 1),
      ),
      child: Row(
        children: [
          // Card icon
          Container(
            width: 54.w,
            height: 54.w,
            decoration: BoxDecoration(
              color: const Color(0xff292929),
              borderRadius: BorderRadius.circular(14.r),
            ),
          ),

          SizedBox(width: 12.w),

          // Card info
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 90.w,
                  height: 16.h,
                  decoration: BoxDecoration(
                    color: const Color(0xff292929),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                ),

                SizedBox(height: 9.h),

                Container(
                  width: 145.w,
                  height: 12.h,
                  decoration: BoxDecoration(
                    color: const Color(0xff292929),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 10.w),

          // Radio
          Container(
            width: 22.w,
            height: 22.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xff292929),
              border: Border.all(color: const Color(0xff555555), width: 1.5),
            ),
          ),

          SizedBox(width: 10.w),

          // Three-dot placeholder
          Container(
            width: 7.w,
            height: 24.h,
            decoration: BoxDecoration(
              color: const Color(0xff292929),
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
        ],
      ),
    );
  }
}

class BankCardsPaginationShimmer extends StatefulWidget {
  const BankCardsPaginationShimmer({super.key});

  @override
  State<BankCardsPaginationShimmer> createState() =>
      BankCardsPaginationShimmerState();
}

class BankCardsPaginationShimmerState extends State<BankCardsPaginationShimmer>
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
