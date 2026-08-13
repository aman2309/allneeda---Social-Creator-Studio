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
import 'package:mr_amani_customer_app/features/privacy_policy/domain/entities/faq.dart';
import 'package:mr_amani_customer_app/features/privacy_policy/presentation/providers/help_provider.dart';
import 'package:provider/provider.dart';

import 'faq_detail_page.dart';

class FaqPage extends StatefulWidget {
  const FaqPage({super.key});

  @override
  State<FaqPage> createState() => _FaqPageState();
}

class _FaqPageState extends State<FaqPage> {
  bool _hasLoaded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ChangeNotifierProvider(
      create: (_) => di.sl<HelpProvider>(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Consumer<HelpProvider>(
            builder: (context, provider, _) {
              // Load FAQs on first build
              if (!_hasLoaded) {
                _hasLoaded = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  provider.loadFaqs();
                });
              }

              return Column(
                children: [
                  const ServicesAppBar(
                    useSliver: false,
                    activeAction: ServicesAppBarAction.help,
                    helpRoute: AppRoutes.faq,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 12.h,
                    ),
                    child: Row(
                      children: [
                        const _BackButton(),
                        SizedBox(width: 12.w),
                        Text(
                          l10n.faqCategoriesTitle,
                          style: AppTypography.h2.copyWith(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.lightBlack,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: _buildContent(provider, l10n)),
                  SizedBox(height: 24.h),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(HelpProvider provider, AppLocalizations l10n) {
    if (provider.isLoadingFaqs) {
      return const Center(child: LoadingIndicator());
    }

    if (provider.faqError != null) {
      return AppErrorWidget(
        failure: provider.faqError!,
        onRetry: () => provider.loadFaqs(),
      );
    }

    if (provider.faqs.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Text(
            l10n.translate('noFaqsAvailable') ?? 'No FAQs available',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              color: AppColors.lightBlack,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 0.w),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.circular(20.r),
        ),
        padding: EdgeInsets.all(16.w),
        child: SingleChildScrollView(
          child: Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children: provider.faqs
                .map((faq) => _FaqCard(faq: faq, l10n: l10n))
                .toList(),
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
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Icon(Icons.arrow_back, size: 18.w, color: Colors.black),
      ),
    );
  }
}

class _FaqCard extends StatelessWidget {
  const _FaqCard({required this.faq, required this.l10n});

  final Faq faq;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final double cardWidth = (1.sw - 40.w - 12.w) / 2;

    return SizedBox(
      width: cardWidth,
      child: InkWell(
        onTap: () {
          context.push(
            AppRoutes.faqDetail,
            extra: FaqDetailPageData(
              title: faq.title,
              items: [
                FaqDetailItem(question: faq.title, answer: faq.description),
              ],
            ),
          );
        },
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFECECEC)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6.r,
                offset: Offset(0, 2.h),
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
          child: Row(
            children: [
              if (faq.emoji.isNotEmpty)
                Container(
                  width: 28.w,
                  height: 28.w,
                  decoration: BoxDecoration(
                    color: AppColors.brandRed.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Center(
                    child: Text(faq.emoji, style: TextStyle(fontSize: 16.sp)),
                  ),
                )
              else
                Container(
                  width: 28.w,
                  height: 28.w,
                  decoration: BoxDecoration(
                    color: AppColors.brandRed.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(
                    Icons.help_outline,
                    color: AppColors.lightBlack,
                    size: 18.w,
                  ),
                ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  faq.title,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightBlack,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
