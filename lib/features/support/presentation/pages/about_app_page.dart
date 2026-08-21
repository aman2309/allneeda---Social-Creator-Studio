import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/error/error_widget.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/loading_indicator.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/features/support/presentation/providers/support_provider.dart';
import 'package:provider/provider.dart';

class AboutAppPage extends StatefulWidget {
  const AboutAppPage({super.key});

  @override
  State<AboutAppPage> createState() => _AboutAppPageState();
}

class _AboutAppPageState extends State<AboutAppPage> {
  bool _hasLoaded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ChangeNotifierProvider(
      create: (_) => di.sl<SupportProvider>(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Consumer<SupportProvider>(
            builder: (context, provider, _) {
              // Load about apps on first build
              if (!_hasLoaded) {
                _hasLoaded = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  provider.loadAboutApps();
                });
              }

              return Column(
                children: [
                  const ServicesAppBar(
                    useSliver: false,
                    activeAction: ServicesAppBarAction.help,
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
                          l10n.aboutAppTitle,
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

  Widget _buildContent(SupportProvider provider, AppLocalizations l10n) {
    if (provider.isLoadingAboutApps) {
      return const Center(child: LoadingIndicator());
    }

    if (provider.aboutAppsError != null) {
      return AppErrorWidget(
        failure: provider.aboutAppsError!,
        onRetry: () => provider.loadAboutApps(),
      );
    }

    if (provider.aboutApps.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Text(
            l10n.translate('noAboutAppAvailable') ??
                'No about app information available',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              color: AppColors.lightBlack,
            ),
          ),
        ),
      );
    }

    // Get the first about app entry (usually there's one active entry)
    final aboutApp = provider.aboutApps.firstWhere(
      (app) => app.status,
      orElse: () => provider.aboutApps.first,
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: SingleChildScrollView(
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF0F0F0),
            borderRadius: BorderRadius.circular(20.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Logo - use API logo if available, otherwise use badge
              if (aboutApp.logo.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(44.r),
                  child: Image.network(
                    aboutApp.logo,
                    width: 88.w,
                    height: 88.w,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _LogoBadge(label: l10n.aboutAppLogoLabel);
                    },
                  ),
                )
              else
                _LogoBadge(label: l10n.aboutAppLogoLabel),
              SizedBox(height: 24.h),
              // About Us content from API
              _Paragraph(text: aboutApp.aboutUs, isEmphasized: false),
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

class _LogoBadge extends StatelessWidget {
  const _LogoBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88.w,
      height: 88.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFFD64C52), Color(0xFFCF2027)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _Paragraph extends StatelessWidget {
  const _Paragraph({required this.text, this.isEmphasized = false});

  final String text;
  final bool isEmphasized;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 12.sp,
          fontWeight: isEmphasized ? FontWeight.w600 : FontWeight.w400,
          color: AppColors.lightBlack,
          height: 1.6,
        ),
        textAlign: TextAlign.left,
      ),
    );
  }
}
