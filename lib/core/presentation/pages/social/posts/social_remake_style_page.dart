import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class SocialRemakeStylePage extends StatelessWidget {
  const SocialRemakeStylePage({super.key, this.remakeContext});

  final Map<String, dynamic>? remakeContext;

  static const _styles = <_RemakeStyle>[
    _RemakeStyle(
      id: 'sideBySide',
      title: 'Side by side',
      description: 'Original video on left. - User video on right.',
      preview: _RemakePreview.sideBySide,
    ),
    _RemakeStyle(
      id: 'myVersion',
      title: 'My Version',
      description: 'Original video on top, user video below.',
      preview: _RemakePreview.stacked,
    ),
    _RemakeStyle(
      id: 'continueStory',
      title: 'Continue story',
      description:
          'The user will pick up the story right where the owner stopped.',
      preview: _RemakePreview.continueStory,
    ),
    _RemakeStyle(
      id: 'react',
      title: 'React',
      description: 'Quick reaction format. Picture in picture layout.',
      preview: _RemakePreview.react,
    ),
  ];

  void _selectStyle(BuildContext context, _RemakeStyle style) {
    context.push(
      AppRoutes.socialRemix,
      extra: <String, dynamic>{...?remakeContext, 'remakeStyle': style.id},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 78.h,
              width: double.infinity,
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(left: 20.w),
                      child: GestureDetector(
                        onTap: () => context.pop(),
                        child: Container(
                          width: 40.w,
                          height: 40.w,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(1000.r),
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 22.w,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      'Choose style',
                      style: AppTypography.h3.copyWith(
                        color: Colors.white,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(32.w, 12.h, 32.w, 32.h),
                physics: const BouncingScrollPhysics(),
                itemCount: _styles.length,
                separatorBuilder: (_, __) => SizedBox(height: 16.h),
                itemBuilder: (context, index) {
                  final style = _styles[index];
                  return _RemakeStyleCard(
                    style: style,
                    onTap: () => _selectStyle(context, style),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RemakeStyleCard extends StatelessWidget {
  const _RemakeStyleCard({required this.style, required this.onTap});

  final _RemakeStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF111111),
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Container(
          height: 154.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: const Color(0xFF343434)),
          ),
          child: Row(
            children: [
              _RemakeStylePreview(type: style.preview),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      style.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Flexible(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Text(
                          style.description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFFAAAAAA),
                            fontSize: 15.sp,
                            height: 1.25,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.white, size: 30.w),
            ],
          ),
        ),
      ),
    );
  }
}

class _RemakeStylePreview extends StatelessWidget {
  const _RemakeStylePreview({required this.type});

  final _RemakePreview type;

  static const _light = Color(0xFF8A8A8A);
  static const _dark = Color(0xFF4C4C4C);
  static const _pip = Color(0xFFBDBDBD);

  Widget _panel({Color color = _dark, BorderRadius? radius}) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: radius ?? BorderRadius.circular(8.r),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget preview;
    switch (type) {
      case _RemakePreview.sideBySide:
        preview = Row(
          children: [
            _panel(color: _light, radius: BorderRadius.circular(10.r)),
            SizedBox(width: 6.w),
            _panel(color: _dark, radius: BorderRadius.circular(24.r)),
          ],
        );
      case _RemakePreview.stacked:
        preview = Column(
          children: [
            _panel(color: _light),
            SizedBox(height: 6.h),
            _panel(color: _dark),
          ],
        );
      case _RemakePreview.continueStory:
        preview = Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                _panel(color: _dark),
                SizedBox(width: 7.w),
                _panel(color: _dark),
              ],
            ),
            Container(
              width: 30.w,
              height: 30.w,
              decoration: const BoxDecoration(
                color: Color(0x997C7C7C),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.chevron_right, color: Colors.white, size: 22.w),
            ),
          ],
        );
      case _RemakePreview.react:
        preview = Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: _light,
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
            ),
            Positioned(
              right: 6.w,
              top: 6.h,
              child: Container(
                width: 42.w,
                height: 35.h,
                decoration: BoxDecoration(
                  color: _pip,
                  borderRadius: BorderRadius.circular(7.r),
                ),
              ),
            ),
          ],
        );
    }

    return Container(
      width: 98.w,
      height: 126.h,
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFF383838)),
      ),
      child: preview,
    );
  }
}

class _RemakeStyle {
  const _RemakeStyle({
    required this.id,
    required this.title,
    required this.description,
    required this.preview,
  });

  final String id;
  final String title;
  final String description;
  final _RemakePreview preview;
}

enum _RemakePreview { sideBySide, stacked, continueStory, react }
