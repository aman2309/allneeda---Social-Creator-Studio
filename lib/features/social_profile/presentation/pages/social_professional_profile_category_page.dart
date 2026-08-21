import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/utils/professional_profile_wizard_state.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';

/// Page for selecting category for professional profile/page
/// Shows search bar and popular categories
class SocialProfessionalProfileCategoryPage extends StatefulWidget {
  const SocialProfessionalProfileCategoryPage({super.key, this.pageName});

  final String? pageName;

  @override
  State<SocialProfessionalProfileCategoryPage> createState() =>
      _SocialProfessionalProfileCategoryPageState();
}

class _SocialProfessionalProfileCategoryPageState
    extends State<SocialProfessionalProfileCategoryPage> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategory;

  final List<String> _popularCategories = [
    'Restaurant',
    'Health/beauty',
    'Musician/band',
    'Supermarket/store',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final pageName = widget.pageName ?? 'your page';

    final title =
        localizations.translate('socialProfessionalProfileCategoryTitle') ??
        'Professional';
    final pageTitleText =
        localizations.translate('socialProfessionalProfileCategoryPageTitle') ??
        'What category best describes {pageName}?';
    final pageTitle = pageTitleText.replaceAll('{pageName}', pageName);
    final description =
        localizations.translate(
          'socialProfessionalProfileCategoryDescription',
        ) ??
        'Choose one category to show on your Page. You can add two extra categories to improve search results.';
    final searchHint =
        localizations.translate(
          'socialProfessionalProfileCategorySearchHint',
        ) ??
        'Search for categories';
    final popularCategoriesLabel =
        localizations.translate('socialProfessionalProfileCategoryPopular') ??
        'Popular categories';
    final createButtonLabel =
        localizations.translate('socialProfessionalProfileCategoryCreate') ??
        'Create';

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header - fixed at top
            _Header(title: title),
            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: 40.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 30.h),
                    // Page title
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        pageTitle,
                        style: AppTypography.h5.copyWith(
                          fontSize: 20.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                          height: 1.4,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    // Description
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        description,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 13.sp,
                          color: const Color(0xFFA4A4A4),
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                          height: 1.4,
                        ),
                      ),
                    ),
                    SizedBox(height: 40.h),
                    // Search bar - editable field
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: AppTextField(
                        controller: _searchController,
                        hintText: searchHint,
                        prefixIcon: Icons.search,
                        fillColor: const Color(0xFF2A2A2A),
                        borderColor: const Color(0xFF2A2A2A),
                        focusedBorderColor: const Color(0xFF2A2A2A),
                        textColor: Colors.white,
                        height: 48.h,
                      ),
                    ),
                    SizedBox(height: 30.h),
                    // Popular categories section
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            popularCategoriesLabel,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 13.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                              height: 1.4,
                            ),
                          ),
                          SizedBox(height: 25.h),
                          // Category buttons - matching Figma layout
                          Wrap(
                            spacing: 10.w,
                            runSpacing: 10.h,
                            children: _popularCategories.map((category) {
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedCategory = category;
                                    _searchController.text = category;
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 10.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2A2A2A),
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Text(
                                    category,
                                    style: AppTypography.bodySmall.copyWith(
                                      fontSize: 15.sp,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Create button - fixed at bottom
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 40.h),
              child: GestureDetector(
                onTap: _selectedCategory != null
                    ? () {
                        final pageName = widget.pageName ?? 'your page';
                        ProfessionalProfileWizardState.instance.pageName =
                            pageName;
                        context.push(
                          '${AppRoutes.socialProfessionalProfileComplete}?pageName=${Uri.encodeComponent(pageName)}',
                        );
                      }
                    : null,
                child: Opacity(
                  opacity: _selectedCategory != null ? 1.0 : 0.5,
                  child: Container(
                    width: double.infinity,
                    height: 48.h,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.dashboardPink,
                          AppColors.dashboardOrange,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      createButtonLabel,
                      style: AppTypography.bodyLarge.copyWith(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Header widget with back button and title
class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              height: 40.w,
              width: 40.w,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 18.w,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            title,
            style: AppTypography.bodyLarge.copyWith(
              fontSize: 16.sp,
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
