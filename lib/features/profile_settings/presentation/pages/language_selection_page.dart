import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Language selection page matching the latest Figma design.
class LanguageSelectionPage extends StatefulWidget {
  const LanguageSelectionPage({super.key});

  @override
  State<LanguageSelectionPage> createState() => _LanguageSelectionPageState();
}

class _LanguageSelectionPageState extends State<LanguageSelectionPage> {
  static const List<_LanguageOption> _languageOptions = [
    _LanguageOption(nativeLabel: 'English', englishLabel: 'Default'),
    _LanguageOption(nativeLabel: 'हिंदी', englishLabel: 'Hindi'),
    _LanguageOption(nativeLabel: 'বাংলা', englishLabel: 'Bengali'),
    _LanguageOption(nativeLabel: 'ગુજરાતી', englishLabel: 'Gujarati'),
    _LanguageOption(nativeLabel: 'ಕನ್ನಡ', englishLabel: 'Kannada'),
    _LanguageOption(nativeLabel: 'മലയാളം', englishLabel: 'Malayalam'),
    _LanguageOption(nativeLabel: 'मराठी', englishLabel: 'Marathi'),
    _LanguageOption(nativeLabel: 'தமிழ்', englishLabel: 'Tamil'),
    _LanguageOption(nativeLabel: 'తెలుగు', englishLabel: 'Telugu'),
  ];

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 12.h),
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
                        'Language',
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
              SizedBox(height: 24.h),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8.r,
                        offset: Offset(0, 0),
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4.r,
                        offset: Offset(0, 0),
                      ),
                    ],
                  ),
                  child: ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: _languageOptions.length,
                    separatorBuilder: (_, __) => Container(
                      height: 1.h,
                      color: const Color(0xFF949494).withValues(alpha: 0.5),
                    ),
                    itemBuilder: (context, index) {
                      final option = _languageOptions[index];
                      final isSelected = index == _selectedIndex;
                      return InkWell(
                        onTap: () => setState(() => _selectedIndex = index),
                        child: Container(
                          height: 80.h,
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 16.h,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: _resolveRowRadius(index),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      option.nativeLabel,
                                      style: AppTypography.bodyLarge.copyWith(
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black,
                                      ),
                                    ),
                                    SizedBox(height: 6.h),
                                    Text(
                                      option.englishLabel,
                                      style: AppTypography.bodySmall.copyWith(
                                        fontSize: 11.sp,
                                        color: const Color(0xFF949494),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _LanguageRadio(isSelected: isSelected),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              SizedBox(height: 24.h),
              SizedBox(
                width: double.infinity,
                height: 56.h,
                child: ElevatedButton(
                  onPressed: () {
                    // TODO: Hook into localization service.
                    context.pop(_languageOptions[_selectedIndex]);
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
                    'Save',
                    style: AppTypography.button.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }

  BorderRadius? _resolveRowRadius(int index) {
    if (index == 0) {
      return BorderRadius.vertical(top: Radius.circular(10.r));
    }
    if (index == _languageOptions.length - 1) {
      return BorderRadius.vertical(bottom: Radius.circular(10.r));
    }
    return null;
  }
}

class _LanguageOption {
  const _LanguageOption({
    required this.nativeLabel,
    required this.englishLabel,
  });

  final String nativeLabel;
  final String englishLabel;
}

class _LanguageRadio extends StatelessWidget {
  const _LanguageRadio({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18.w,
      height: 18.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? AppColors.brandRed : const Color(0xFF949494),
          width: 1.5.w,
        ),
      ),
      child: isSelected
          ? Center(
              child: Container(
                width: 9.w,
                height: 9.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.brandRed,
                ),
              ),
            )
          : null,
    );
  }
}
