import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';

class OffersCouponsPage extends StatelessWidget {
  const OffersCouponsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final solidOffers = _SolidOfferData.build(l10n);
    final promoCodes = _PromoCodeData.build(l10n);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const ServicesAppBar(useSliver: false),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: Row(
                children: [
                  const _BackButton(),
                  SizedBox(width: 12.w),
                  Text(
                    l10n.offersCouponsTitle,
                    style: AppTypography.h2.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.lightBlack,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: 32.h),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: const Color(0xFFCFCFCF)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 16.r,
                          offset: Offset(0, 8.h),
                        ),
                      ],
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.w,
                      vertical: 20.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionHeading(text: l10n.offersSolidTitle),
                        SizedBox(height: 16.h),
                        ...solidOffers.map(
                          (offer) => Padding(
                            padding: EdgeInsets.only(bottom: 14.h),
                            child: _SolidOfferCard(
                              data: offer,
                              onCopy: () => _copyCode(context, offer.code),
                            ),
                          ),
                        ),
                        SizedBox(height: 20.h),
                        _SectionHeading(text: l10n.offersPromoTitle),
                        SizedBox(height: 16.h),
                        ...promoCodes.map(
                          (promo) => Padding(
                            padding: EdgeInsets.only(bottom: 16.h),
                            child: _PromoCodeCard(
                              data: promo,
                              onCopy: () => _copyCode(context, promo.codeValue),
                            ),
                          ),
                        ),
                      ],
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

  void _copyCode(BuildContext context, String code) async {
    final l10n = AppLocalizations.of(context)!;
    await Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.offersCopySuccess)));
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        width: 36.w,
        height: 36.w,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white),
        child: Icon(Icons.arrow_back_ios, size: 18.w, color: Colors.black),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.bodyLarge.copyWith(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.lightBlack,
      ),
    );
  }
}

class _SolidOfferData {
  const _SolidOfferData({
    required this.title,
    required this.code,
    required this.gradient,
    required this.assetPath,
  });

  final String title;
  final String code;
  final List<Color> gradient;
  final String assetPath;

  static List<_SolidOfferData> build(AppLocalizations l10n) => [
    _SolidOfferData(
      title: l10n.offersCardFruitsTitle,
      code: '3873CU',
      gradient: const [Color(0xFF0A9A45), Color(0xFF40CF6B)],
      assetPath: 'assets/images/deals/deals_fresh_fruits2.png',
    ),
    _SolidOfferData(
      title: l10n.offersCardDetergentTitle,
      code: '3873CU',
      gradient: const [Color(0xFF3C1DA3), Color(0xFF6F3EEB)],
      assetPath: 'assets/images/deals/deals_household_products.png',
    ),
    _SolidOfferData(
      title: l10n.offersCardDeliveryTitle,
      code: '3873CU',
      gradient: const [Color(0xFFB11116), Color(0xFFE13C1F)],
      assetPath: 'assets/images/deals/deals_fresh_fruits.png',
    ),
  ];
}

class _SolidOfferCard extends StatelessWidget {
  const _SolidOfferCard({required this.data, required this.onCopy});

  final _SolidOfferData data;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      height: 140.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          colors: data.gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  data.title,
                  style: AppTypography.bodyLarge.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: onCopy,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 7.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(40.r),
                    ),
                    child: Text(
                      '${l10n.offersCardCodePrefix} ${data.code}',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brandRed,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          SizedBox(
            height: 102.h,
            width: 110.w,
            child: Image.asset(data.assetPath, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }
}

class _PromoCodeData {
  const _PromoCodeData({
    required this.codeLabel,
    required this.codeValue,
    required this.description,
    required this.minOrderText,
    required this.validText,
    required this.gradient,
  });

  final String codeLabel;
  final String codeValue;
  final String description;
  final String minOrderText;
  final String validText;
  final List<Color> gradient;

  static List<_PromoCodeData> build(AppLocalizations l10n) => [
    _PromoCodeData(
      codeLabel: l10n.offersPromoFirstCode,
      codeValue: 'FIRST50',
      description: l10n.offersPromoFirstDescription,
      minOrderText: l10n.offersPromoFirstMinOrder,
      validText: l10n.offersPromoFirstValidity,
      gradient: const [Color(0xFF6F00FF), Color(0xFFBB3FFF)],
    ),
    _PromoCodeData(
      codeLabel: l10n.offersPromoSecondCode,
      codeValue: 'MONSOON20',
      description: l10n.offersPromoSecondDescription,
      minOrderText: l10n.offersPromoSecondMinOrder,
      validText: l10n.offersPromoSecondValidity,
      gradient: const [Color(0xFFFE5122), Color(0xFFFD1D1D)],
    ),
  ];
}

class _PromoCodeCard extends StatelessWidget {
  const _PromoCodeCard({required this.data, required this.onCopy});

  final _PromoCodeData data;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          colors: data.gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.codeLabel,
            style: AppTypography.bodyLarge.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            data.description,
            style: AppTypography.bodyLarge.copyWith(
              fontSize: 14.5.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  data.minOrderText,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  '⏰ ${data.validText}',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          SizedBox(
            height: 36.h,
            width: double.infinity,
            child: TextButton(
              onPressed: onCopy,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.white.withValues(alpha: 0.27),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(32.r),
                ),
              ),
              child: Text(
                l10n.offersCopyCodeButton,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
