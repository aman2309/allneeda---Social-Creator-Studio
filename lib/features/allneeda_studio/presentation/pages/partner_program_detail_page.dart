import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PartnerProgramDetailPage extends StatelessWidget {
  final String title;
  final String description;
  final String image;
  final String buttonText;

  final List<String> responsibilities;
  final List<String> dailyTasks;
  final List<String> rewards;

  const PartnerProgramDetailPage({
    super.key,
    required this.title,
    required this.description,
    required this.image,
    required this.buttonText,
    required this.responsibilities,
    required this.dailyTasks,
    required this.rewards,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 110.h),
                    child: Column(
                      children: [
                        _BackButton(
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                        ),

                        SizedBox(height: 18.h),

                        _ProgramHero(
                          title: title,
                          description: description,
                          image: image,
                        ),

                        SizedBox(height: 26.h),

                        _ProgramCard(
                          title: 'Responsibilities',
                          icon: Icons.inventory_2_outlined,
                          items: responsibilities,
                        ),

                        SizedBox(height: 20.h),

                        _ProgramCard(
                          title: 'Daily tasks',
                          icon: Icons.calendar_month_outlined,
                          items: dailyTasks,
                        ),

                        SizedBox(height: 20.h),

                        _ProgramCard(
                          title: 'Rewards',
                          icon: Icons.card_giftcard_outlined,
                          items: rewards,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            _BottomApplyBar(buttonText: buttonText),
          ],
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  final VoidCallback onTap;

  const _BackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: EdgeInsets.all(8.w),
          child: Icon(
            Icons.arrow_back_rounded,
            color: Colors.white,
            size: 27.sp,
          ),
        ),
      ),
    );
  }
}

class _ProgramHero extends StatelessWidget {
  final String title;
  final String description;
  final String image;

  const _ProgramHero({
    required this.title,
    required this.description,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(image, width: 120.w, height: 120.w, fit: BoxFit.contain),

        SizedBox(height: 18.h),

        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 26.sp,
            fontWeight: FontWeight.w700,
            height: 1.1,
            letterSpacing: -0.5,
          ),
        ),

        SizedBox(height: 8.h),

        Text(
          description,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFFD0D0D0),
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}

class _ProgramCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<String> items;

  const _ProgramCard({
    required this.title,
    required this.icon,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(15.w, 15.h, 15.w, 15.h),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              Container(
                width: 70.w,
                height: 70.w,
                decoration: const BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 24.sp),
              ),
            ],
          ),

          SizedBox(height: 10.h),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: items
                .map(
                  (item) => Padding(
                    padding: EdgeInsets.only(bottom: 13.h),
                    child: _ProgramItem(text: item),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _ProgramItem extends StatelessWidget {
  final String text;

  const _ProgramItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 18.w,
          height: 18.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF20C94F), width: 1.2),
          ),
          child: Icon(Icons.check, color: const Color(0xFF20C94F), size: 12.sp),
        ),

        SizedBox(width: 8.w),

        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: const Color(0xFFE5E5E5),
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              height: 1.25,
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomApplyBar extends StatelessWidget {
  final String buttonText;

  const _BottomApplyBar({required this.buttonText});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(22.w, 18.h, 22.w, 14.h),
        decoration: const BoxDecoration(
          color: Color(0xFF111111),
          border: Border(top: BorderSide(color: Color(0xFF202020), width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            width: double.infinity,
            height: 50.h,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF159BFF),
                    Color(0xFFB43BE5),
                    Color(0xFFFF1E6D),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16.r),
                  onTap: () {
                    // TODO:
                    // Connect the respective program registration flow here.
                  },
                  child: Center(
                    child: Text(
                      buttonText,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
