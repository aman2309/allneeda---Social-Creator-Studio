import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../themes/app_colors.dart';
import '../../../../themes/app_typography.dart';
import '../../../../localization/app_localizations.dart';

/// Studio Currency settings page - choose monetization currency.
class StudioCurrencyPage extends StatefulWidget {
  const StudioCurrencyPage({super.key});

  @override
  State<StudioCurrencyPage> createState() => _StudioCurrencyPageState();
}

class _StudioCurrencyPageState extends State<StudioCurrencyPage> {
  // Default selection matches Studio Settings summary.
  String _selectedCode = 'USD';

  static const List<_CurrencyOption> _options = [
    _CurrencyOption(code: 'USD', label: 'US Dollar'),
    _CurrencyOption(code: 'EUR', label: 'Euro'),
    _CurrencyOption(code: 'GBP', label: 'British Pound'),
    _CurrencyOption(code: 'AUD', label: 'Australian Dollar'),
    _CurrencyOption(code: 'CAD', label: 'Canadian Dollar'),
    _CurrencyOption(code: 'INR', label: 'Indian Rupee'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cameraBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(
                            context,
                          )!.translate('allneedaStudioCurrencyDescription') ??
                          'Choose the currency used to display your earnings and monetization insights in Allneeda Studio.',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondaryDark,
                        fontSize: 13.sp,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceDark,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _options.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          color: Colors.white.withValues(alpha: 0.06),
                        ),
                        itemBuilder: (context, index) {
                          final option = _options[index];
                          final isSelected = option.code == _selectedCode;
                          return InkWell(
                            onTap: () {
                              setState(() {
                                _selectedCode = option.code;
                              });
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 14.h,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          option.code,
                                          style: AppTypography.h6.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          _localizedLabel(
                                            AppLocalizations.of(context)!,
                                            option.label,
                                          ),
                                          style: AppTypography.bodyMedium
                                              .copyWith(
                                                color:
                                                    AppColors.textSecondaryDark,
                                                fontSize: 12.sp,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  _CurrencyRadio(isSelected: isSelected),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 12.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: EdgeInsets.all(8.w),
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(1000.r),
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  'assets/icons/social/studio/back_arrow.svg',
                  width: 20.w,
                  height: 20.w,
                  colorFilter: const ColorFilter.mode(
                    Colors.black,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              l10n.translate('allneedaStudioCurrencyTitle') ?? 'Currency',
              style: AppTypography.h5.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(width: 48.w),
        ],
      ),
    );
  }
}

class _CurrencyOption {
  const _CurrencyOption({required this.code, required this.label});

  final String code;
  final String label;
}

String _localizedLabel(AppLocalizations l10n, String label) {
  switch (label) {
    case 'US Dollar':
      return l10n.translate('allneedaStudioCurrencyUsd') ?? label;
    case 'Euro':
      return l10n.translate('allneedaStudioCurrencyEur') ?? label;
    case 'British Pound':
      return l10n.translate('allneedaStudioCurrencyGbp') ?? label;
    case 'Australian Dollar':
      return l10n.translate('allneedaStudioCurrencyAud') ?? label;
    case 'Canadian Dollar':
      return l10n.translate('allneedaStudioCurrencyCad') ?? label;
    case 'Indian Rupee':
      return l10n.translate('allneedaStudioCurrencyInr') ?? label;
    default:
      return label;
  }
}

class _CurrencyRadio extends StatelessWidget {
  const _CurrencyRadio({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected
              ? AppColors.dashboardPink
              : Colors.white.withValues(alpha: 0.4),
          width: 1.6.w,
        ),
      ),
      alignment: Alignment.center,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 10.w,
        height: 10.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected ? AppColors.dashboardPink : Colors.transparent,
        ),
      ),
    );
  }
}
