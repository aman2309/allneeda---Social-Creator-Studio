import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/widgets/error/error_widget.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/loading_indicator.dart';
import 'package:mr_amani_customer_app/features/privacy_policy/domain/entities/faq.dart';
import 'package:mr_amani_customer_app/features/privacy_policy/presentation/providers/help_provider.dart';
import 'package:provider/provider.dart';

import '../../../../navigation/app_routes.dart';
import '../../../../themes/app_colors.dart';

/// Help and feedback screen for social profile - matches Figma design exactly.
/// Flow: FAQs section (from API) + Send feedback, Chat with us, Contact us buttons.
class SocialHelpFeedbackPage extends StatefulWidget {
  const SocialHelpFeedbackPage({super.key});

  @override
  State<SocialHelpFeedbackPage> createState() => _SocialHelpFeedbackPageState();
}

class _SocialHelpFeedbackPageState extends State<SocialHelpFeedbackPage> {
  final List<int> _expandedFaqIndices = [];
  bool _hasLoaded = false;

  void _toggleFaq(int index) {
    setState(() {
      if (_expandedFaqIndices.contains(index)) {
        _expandedFaqIndices.remove(index);
      } else {
        _expandedFaqIndices.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ChangeNotifierProvider(
      create: (_) => di.sl<HelpProvider>(),
      child: Scaffold(
        backgroundColor: const Color(0xFF111111),
        body: SafeArea(
          bottom: false,
          child: Consumer<HelpProvider>(
            builder: (context, provider, _) {
              if (!_hasLoaded) {
                _hasLoaded = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  provider.loadFaqs();
                });
              }

              final title =
                  l10n.translate('helpAndFeedbackTitle') ?? 'Help and feedback';
              final faqsLabel = l10n.translate('helpAndFeedbackFaqs') ?? 'FAQs';
              final sendFeedbackLabel =
                  l10n.translate('helpAndFeedbackSendFeedback') ??
                  'Send feedback';
              final chatLabel =
                  l10n.translate('helpAndFeedbackChatWithUs') ?? 'Chat with us';
              final contactLabel =
                  l10n.translate('helpAndFeedbackContactUs') ?? 'Contact us';

              final activeFaqs = provider.faqs
                  .where((faq) => faq.status)
                  .toList();

              return Column(
                children: [
                  _Header(title: title),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 18.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 16.h),
                          Text(
                            faqsLabel,
                            style: GoogleFonts.inter(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              height: 1.475,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          if (provider.isLoadingFaqs)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 32.h),
                              child: const Center(child: LoadingIndicator()),
                            )
                          else if (provider.faqError != null)
                            AppErrorWidget(
                              failure: provider.faqError!,
                              onRetry: () => provider.loadFaqs(),
                            )
                          else if (activeFaqs.isEmpty)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 16.h),
                              child: Text(
                                l10n.translate('noFaqsAvailable') ??
                                    'No FAQs available',
                                style: GoogleFonts.poppins(
                                  fontSize: 13.sp,
                                  color: Colors.white70,
                                ),
                              ),
                            )
                          else
                            ...List.generate(activeFaqs.length, (i) {
                              final faq = activeFaqs[i];
                              return Padding(
                                padding: EdgeInsets.only(bottom: 10.h),
                                child: _FaqItem(
                                  question: _formatQuestion(faq),
                                  answer: faq.description,
                                  isExpanded: _expandedFaqIndices.contains(i),
                                  onTap: () => _toggleFaq(i),
                                ),
                              );
                            }),
                          SizedBox(height: 24.h),
                          _GradientButton(
                            label: sendFeedbackLabel,
                            onTap: () => context.push(AppRoutes.socialFeedback),
                          ),
                          SizedBox(height: 29.h),
                          _GradientButton(
                            label: chatLabel,
                            onTap: () => context.push(AppRoutes.chatSupport),
                          ),
                          SizedBox(height: 29.h),
                          _GradientButton(
                            label: contactLabel,
                            onTap: () =>
                                context.push(AppRoutes.socialContactUs),
                          ),
                          SizedBox(height: 24.h),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  String _formatQuestion(Faq faq) {
    final prefix = faq.emoji.isNotEmpty ? '${faq.emoji} ' : '';
    return '${prefix}Q: ${faq.title}';
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 0, 18.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              height: 40.w,
              width: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 18.w,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(width: 40.w),
        ],
      ),
    );
  }
}

class _FaqItem extends StatelessWidget {
  const _FaqItem({
    required this.question,
    required this.answer,
    required this.isExpanded,
    required this.onTap,
  });

  final String question;
  final String answer;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 354.w,
        padding: EdgeInsets.symmetric(horizontal: 13.5.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: const Color(0xFF353536),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    question,
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      height: 22.918 / 13,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Icon(
                  isExpanded ? Icons.remove : Icons.add,
                  color: Colors.white,
                  size: 14.w,
                ),
              ],
            ),
            if (isExpanded && answer.isNotEmpty) ...[
              SizedBox(height: 8.h),
              Text(
                answer,
                style: GoogleFonts.poppins(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 51.h,
        width: 354.w,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(10.r),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
