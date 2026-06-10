import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/dialogs/merchant_app_prompt_dialog.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';

/// Pro Biz page for managing business account onboarding.
class ProBizPage extends StatelessWidget {
  const ProBizPage({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final categories = _ProBizCategory.values(localizations);

    void openMerchantDialog() => showMerchantAppDialog(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.only(
                left: 0.w,
                right: 0.w,
                top: 0.h,
                bottom: 20.h,
              ),
              sliver: SliverToBoxAdapter(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(20.r),
                      bottomRight: Radius.circular(20.r),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 22.r,
                        offset: Offset(0, 5.h),
                      ),
                    ],
                  ),
                  child: ServicesAppBar(
                    useSliver: false,
                    locationName: localizations.proBizLocationNewYork,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  children: [
                    _ProBizIntro(
                      title: localizations.proBizTitle,
                      subtitle: localizations.proBizSubtitle,
                    ),
                    SizedBox(height: 24.h),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        localizations.proBizChooseCategory,
                        style: AppTypography.h5.copyWith(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 36.h),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final category = categories[index];
                  return _CategoryCard(
                    title: category.title,
                    iconPath: category.iconPath,
                    onTap: openMerchantDialog,
                  );
                }, childCount: categories.length),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12.w,
                  mainAxisSpacing: 12.h,
                  mainAxisExtent: 136.h,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProBizIntro extends StatelessWidget {
  const _ProBizIntro({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          style: AppTypography.h4.copyWith(
            fontSize: 19.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.lightBlack,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 8.h),
        Text(
          subtitle,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.sp,
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.title,
    required this.iconPath,
    this.onTap,
  });

  final String title;
  final String iconPath;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: const Color(0xFFC2C2C2), width: 1.w),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 8.9.r,
                offset: Offset(0, 0),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  iconPath,
                  width: 62.w,
                  height: 62.w,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: 10.h),
                Flexible(
                  child: Text(
                    title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.lightBlack,
                      height: 1.2,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProBizCategory {
  const _ProBizCategory({required this.title, required this.iconPath});

  final String title;
  final String iconPath;

  static List<_ProBizCategory> values(AppLocalizations localizations) {
    return [
      _ProBizCategory(
        title: localizations.proBizCategoryFood,
        iconPath: 'assets/icons/pro_biz/category_food_beverages.svg',
      ),
      _ProBizCategory(
        title: localizations.proBizCategoryGrocery,
        iconPath: 'assets/icons/pro_biz/category_grocery.svg',
      ),
      _ProBizCategory(
        title: localizations.proBizCategoryShopping,
        iconPath: 'assets/icons/pro_biz/category_shopping_store.svg',
      ),
      _ProBizCategory(
        title: localizations.proBizCategoryIt,
        iconPath: 'assets/icons/pro_biz/category_it_service.svg',
      ),
      _ProBizCategory(
        title: localizations.proBizCategoryHomeServices,
        iconPath: 'assets/icons/pro_biz/category_home_service.svg',
      ),
      _ProBizCategory(
        title: localizations.proBizCategoryJob,
        iconPath: 'assets/icons/pro_biz/category_job.svg',
      ),
    ];
  }
}
