import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/error/error_widget.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/loading_indicator.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/features/payment_methods/domain/entities/payment_method.dart';
import 'package:mr_amani_customer_app/features/payment_methods/presentation/providers/payment_methods_provider.dart';
import 'package:provider/provider.dart';

class PaymentMethodsPage extends StatefulWidget {
  const PaymentMethodsPage({super.key});

  @override
  State<PaymentMethodsPage> createState() => _PaymentMethodsPageState();
}

class _PaymentMethodsPageState extends State<PaymentMethodsPage> {
  bool _hasLoaded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ChangeNotifierProvider(
      create: (_) => di.sl<PaymentMethodsProvider>(),
      child: Scaffold(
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
                      l10n.paymentMethodsTitle,
                      style: AppTypography.h2.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.lightBlack,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Consumer<PaymentMethodsProvider>(
                      builder: (context, provider, _) {
                        // Load payment methods on first build
                        if (!_hasLoaded) {
                          _hasLoaded = true;
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            provider.loadPaymentMethods();
                          });
                        }

                        if (provider.isLoading) {
                          return const Center(child: LoadingIndicator());
                        }

                        if (provider.error != null) {
                          return Center(
                            child: AppErrorWidget(
                              failure: provider.error!,
                              onRetry: () => provider.loadPaymentMethods(),
                            ),
                          );
                        }

                        if (provider.paymentMethods.isEmpty) {
                          return Center(
                            child: Text(
                              'No payment methods available',
                              style: AppTypography.bodyMedium.copyWith(
                                color: AppColors.lightBlack,
                              ),
                            ),
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 12.h,
                              ),
                              child: Text(
                                l10n.paymentMethodsSavedTitle,
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF323135),
                                ),
                              ),
                            ),
                            Expanded(
                              child: ListView.separated(
                                itemCount: provider.paymentMethods.length,
                                padding: EdgeInsets.only(bottom: 20.h),
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: 12.h),
                                itemBuilder: (context, index) {
                                  final paymentMethod =
                                      provider.paymentMethods[index];
                                  return _PaymentMethodTile(
                                    paymentMethod: paymentMethod,
                                  );
                                },
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.fromLTRB(4.w, 0, 4.w, 20.h),
                              child: _AddCardButton(
                                label: l10n.paymentMethodsAddCard,
                                onTap: () => context.push(AppRoutes.addCard),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [],
        ),
        child: Icon(Icons.arrow_back_ios, size: 18.w, color: Colors.black),
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  const _PaymentMethodTile({required this.paymentMethod});

  final PaymentMethod paymentMethod;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final borderColor = paymentMethod.status
        ? AppColors.brandRed
        : const Color(0xFFE0E0E5);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: borderColor, width: 1.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: Row(
        children: [
          _PaymentMethodBadge(
            emoji: paymentMethod.emoji,
            name: paymentMethod.paymentMethod,
            isActive: paymentMethod.status,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        paymentMethod.paymentMethod,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: paymentMethod.status
                              ? AppColors.brandRed
                              : AppColors.lightBlack,
                        ),
                      ),
                    ),
                    if (paymentMethod.status)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandRed,
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Text(
                          l10n.paymentMethodsDefaultBadge,
                          style: AppTypography.labelSmall.copyWith(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Container(
            width: 20.w,
            height: 20.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: paymentMethod.status
                    ? AppColors.brandRed
                    : const Color(0xFFCECDD4),
                width: 2.w,
              ),
            ),
            alignment: Alignment.center,
            child: paymentMethod.status
                ? Container(
                    width: 10.w,
                    height: 10.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.brandRed,
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodBadge extends StatelessWidget {
  const _PaymentMethodBadge({
    required this.emoji,
    required this.name,
    required this.isActive,
  });

  final String emoji;
  final String name;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.brandRed : AppColors.lightBlack;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: color.withOpacity(isActive ? 1 : 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (emoji.isNotEmpty) ...[
            Text(emoji, style: TextStyle(fontSize: 16.sp)),
            SizedBox(width: 6.w),
          ],
          Text(
            name,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddCardButton extends StatelessWidget {
  const _AddCardButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        height: 54.h,
        decoration: BoxDecoration(
          color: const Color(0xFFE8E8E8),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFFCECDD4)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: 24.w, color: const Color(0xFF323135)),
            SizedBox(width: 10.w),
            Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF323135),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
