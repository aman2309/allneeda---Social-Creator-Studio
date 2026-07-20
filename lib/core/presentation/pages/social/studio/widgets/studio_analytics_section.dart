import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../localization/app_localizations.dart';
import '../../../../../navigation/app_routes.dart';
import '../../../../../themes/app_colors.dart';
import '../../../../../themes/app_typography.dart';
import 'studio_section_card.dart';

/// Analytics section displaying views, net followers, and likes metrics.
class StudioAnalyticsSection extends StatelessWidget {
  const StudioAnalyticsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return StudioSectionCard(
      title: l10n.translate('allneedaStudioSectionAnalytics') ?? 'Analytics',
      onTap: () {
        // Navigate to social earnings summary when analytics is tapped
        context.push(AppRoutes.socialEarningsSummary);
      },
      child: Row(
        children: [
          Expanded(
            child: _AnalyticsMetric(
              label:
                  l10n.translate('allneedaStudioAnalyticsMetricAnalytics') ??
                  'Analytics',
              value: '0',
              change: '100% 7d',
              isHighlighted: true,
            ),
          ),
          Expanded(
            child: _AnalyticsMetric(
              label:
                  l10n.translate('allneedaStudioAnalyticsMetricNetFollowers') ??
                  'Net followers',
              value: '0',
              change: '0% 7d',
            ),
          ),
          Expanded(
            child: _AnalyticsMetric(
              label:
                  l10n.translate('allneedaStudioAnalyticsMetricLikes') ??
                  'Likes',
              value: '0',
              change: '0% 7d',
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalyticsMetric extends StatelessWidget {
  const _AnalyticsMetric({
    required this.label,
    required this.value,
    required this.change,
    this.isHighlighted = false,
  });

  final String label;
  final String value;
  final String change;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: AppColors.textSecondaryDark,
            fontSize: 11.sp,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: AppTypography.h4.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
          ),
        ),
        SizedBox(height: 4.h),
        Row(
          children: [
            if (isHighlighted)
              Icon(
                Icons.arrow_upward,
                size: 12.sp,
                color: AppColors.dashboardPink,
              ),
            SizedBox(width: 4.w),
            Text(
              change,
              style: AppTypography.caption.copyWith(
                color: isHighlighted
                    ? AppColors.dashboardPink
                    : AppColors.textSecondaryDark,
                fontSize: 11.sp,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
