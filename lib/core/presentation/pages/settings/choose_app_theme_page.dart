import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Page allowing the user to select between predefined app color themes.
class ChooseAppThemePage extends StatefulWidget {
  const ChooseAppThemePage({super.key});

  @override
  State<ChooseAppThemePage> createState() => _ChooseAppThemePageState();
}

class _ChooseAppThemePageState extends State<ChooseAppThemePage> {
  final List<_ThemeOption> _options = const [
    _ThemeOption(
      id: 'red_white',
      title: 'Red & White',
      accentColor: Color(0xFFCF2027),
      backgroundColor: Color(0xFFFFEDEE),
    ),
    _ThemeOption(
      id: 'blue_white',
      title: 'Blue & White',
      accentColor: Color(0xFF3B6BF7),
      backgroundColor: Color(0xFFF2F2F2),
    ),
  ];

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            children: [
              SizedBox(height: 16.h),
              Row(
                children: [
                  SizedBox(
                    width: 40.w,
                    height: 40.w,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12.r),
                        onTap: () => context.pop(),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          size: 20.w,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Choose Your App Theme',
                        style: AppTypography.h4.copyWith(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 40.w),
                ],
              ),
              SizedBox(height: 18.h),
              Text(
                'Personalize your app experience by selecting a color theme.',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 12.sp,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 28.h),
              Expanded(
                child: ListView.separated(
                  itemCount: _options.length,
                  padding: EdgeInsets.zero,
                  separatorBuilder: (_, __) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    final option = _options[index];
                    final isSelected = index == _selectedIndex;
                    return _ThemeCard(
                      option: option,
                      isSelected: isSelected,
                      onTap: () => setState(() => _selectedIndex = index),
                    );
                  },
                ),
              ),
              SizedBox(height: 32.h),
              SizedBox(
                width: double.infinity,
                height: 56.h,
                child: ElevatedButton(
                  onPressed: () {
                    // TODO: Integrate with theme provider/service.
                    context.pop(_options[_selectedIndex]);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandRed,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                    elevation: 4,
                    shadowColor: Colors.black.withValues(alpha: 0.25),
                  ),
                  child: Text(
                    'Apply',
                    style: AppTypography.button.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 32.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final _ThemeOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(12.r);
    final highlightColor = isSelected
        ? option.backgroundColor
        : const Color(0xFFF5F5F5);

    return InkWell(
      onTap: onTap,
      borderRadius: borderRadius,
      child: Ink(
        decoration: BoxDecoration(
          color: highlightColor,
          borderRadius: borderRadius,
          border: Border.all(
            color: isSelected ? option.accentColor : Colors.transparent,
            width: 1.2.w,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
          child: Row(
            children: [
              _ThemeRadioIndicator(
                isSelected: isSelected,
                activeColor: option.accentColor,
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      option.title,
                      style: AppTypography.bodyLarge.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeRadioIndicator extends StatelessWidget {
  const _ThemeRadioIndicator({
    required this.isSelected,
    required this.activeColor,
  });

  final bool isSelected;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF303030), width: 1.2.w),
        color: Colors.white,
      ),
      child: isSelected
          ? Center(
              child: Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: activeColor,
                ),
              ),
            )
          : null,
    );
  }
}

class _ThemeOption {
  const _ThemeOption({
    required this.id,
    required this.title,
    required this.accentColor,
    required this.backgroundColor,
  });

  final String id;
  final String title;
  final Color accentColor;
  final Color backgroundColor;
}
