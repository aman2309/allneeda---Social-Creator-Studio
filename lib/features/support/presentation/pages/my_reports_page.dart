import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:mr_amani_customer_app/features/support/presentation/widgets/my_reports_widgets.dart';
import 'package:provider/provider.dart';

/// "My reports" screen — shows the current report status card and a
/// data-driven timeline of all reports submitted by the authenticated user.
class MyReportsPage extends StatefulWidget {
  const MyReportsPage({
    super.key,
    required this.realPostId,
    required this.username,
    required this.thumbnailUrl,
    required this.reelProvider,
    this.initialStatusLabel,
    this.reportId,
  });

  final int? realPostId;

  /// Reported post author (dynamic fallback for timeline entries).
  final String username;

  /// Reported post thumbnail (dynamic).
  final String thumbnailUrl;

  /// Same provider instance used by the feed/report flow.
  final SocialReelProvider reelProvider;

  /// Status label reported by the create-report API — used for the status
  /// pill until the reports list provides a value.
  final String? initialStatusLabel;

  /// `Reel_Reports_id` returned by the create-report API. When set, the
  /// screen fetches this report's live status via GET getById/{id}.
  final int? reportId;

  @override
  State<MyReportsPage> createState() => _MyReportsPageState();
}

class _MyReportsPageState extends State<MyReportsPage> {
  static const Color _cardColor = AppColors.reportCardBg;
  static const Color _statusGold = AppColors.reportStatusGold;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Current report's live status via GET getById/{Reel_Reports_id}.
      final id = widget.reportId;
      if (id != null) {
        widget.reelProvider.loadReelReportById(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
              child: SizedBox(
                width: double.infinity,
                height: 44.h,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Icon(
                          Icons.arrow_back,
                          size: 24.w,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Text(
                      'My reports',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.h2.copyWith(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Expanded(
              child: ChangeNotifierProvider<SocialReelProvider>.value(
                value: widget.reelProvider,
                child: Consumer<SocialReelProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoadingReelReportById &&
                        provider.myReelReports.isEmpty) {
                      return const MyReportsSkeleton();
                    }

                    final entries = _parseEntries(provider.myReelReports);

                    if (entries.isEmpty) {
                      return _buildEmptyState(provider);
                    }

                    return SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 24.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStatusCard(entries),
                          SizedBox(height: 16.h),
                          _buildTimelineCard(entries),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Status card
  // -------------------------------------------------------------------------

  Widget _buildStatusCard(List<ReportTimelineEntry> entries) {
    // Newest entry wins; fall back to the API-provided status label, then a
    // sensible default — never hardcoded user data.
    final status = (entries.isNotEmpty && entries.first.status.isNotEmpty)
        ? entries.first.status
        : ((widget.initialStatusLabel?.isNotEmpty ?? false)
              ? widget.initialStatusLabel!
              : 'Under review');

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reviewing your report',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 10.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: _statusGold.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                  child: Text(
                    status,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w300,
                      color: _statusGold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 14.w),
          _buildThumbnail(),
        ],
      ),
    );
  }

  Widget _buildThumbnail() {
    final url = widget.thumbnailUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        width: 84.w,
        height: 84.w,
        color: AppColors.surfaceDark,
        child: url.isEmpty
            ? Icon(Icons.movie_outlined, size: 30.w, color: Colors.white38)
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.movie_outlined,
                  size: 30.w,
                  color: Colors.white38,
                ),
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  );
                },
              ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Timeline card
  // -------------------------------------------------------------------------

  Widget _buildTimelineCard(List<ReportTimelineEntry> entries) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++)
            TimelineEntryTile(
              entry: entries[i],
              isLast: i == entries.length - 1,
            ),
        ],
      ),
    );
  }

  List<ReportTimelineEntry> _parseEntries(List<Map<String, dynamic>> raw) {
    final entries = <ReportTimelineEntry>[];

    for (final map in raw) {
      DateTime? date;
      for (final key in const [
        'createdAt',
        'created_at',
        'createdDate',
        'Created_date',
        'timestamp',
      ]) {
        final value = map[key];
        if (value != null) {
          date = DateTime.tryParse(value.toString());
          if (date != null) break;
        }
      }

      final reason = (map['reason'] ?? map['reportType'] ?? '')
          .toString()
          .trim();

      var status = (map['status'] ?? map['reportStatus'] ?? '')
          .toString()
          .trim();
      if (status.isEmpty || status.toLowerCase() == 'pending') {
        status = 'Under review';
      }

      var username =
          (map['senderName'] ??
                  map['username'] ??
                  map['reportedUserName'] ??
                  '')
              .toString()
              .trim();
      if (username.isEmpty) username = widget.username;

      entries.add(
        ReportTimelineEntry(
          date: date,
          reason: reason,
          status: status,
          username: username,
        ),
      );
    }

    return entries;
  }

  // -------------------------------------------------------------------------
  // Loading / empty / error states
  // -------------------------------------------------------------------------

  Widget _buildEmptyState(SocialReelProvider provider) {
    final failure = provider.reelReportByIdError;
    final hasError = failure != null && provider.myReelReports.isEmpty;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.report_outlined,
              size: 52.w,
              color: Colors.white.withValues(alpha: 0.3),
            ),
            SizedBox(height: 14.h),
            Text(
              hasError
                  ? (failure.message ?? 'Could not load your reports')
                  : 'No reports yet',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
            if (hasError && widget.reportId != null) ...[
              SizedBox(height: 16.h),
              TextButton(
                onPressed: () => provider.loadReelReportById(widget.reportId!),
                child: Text(
                  'Retry',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
