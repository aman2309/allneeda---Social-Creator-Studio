import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:mr_amani_customer_app/features/support/data/services/report_notification_service.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../export.dart';

class SocialReportPage extends StatefulWidget {
  const SocialReportPage({
    super.key,
    required this.realPostId,
    this.creatorMongoId,
  });

  final int realPostId;
  final String? creatorMongoId;

  @override
  State<SocialReportPage> createState() => _SocialReportPageState();
}

class _SocialReportPageState extends State<SocialReportPage> {
  final ValueNotifier<bool> _submitLoadingNotifier = ValueNotifier<bool>(false);

  final ValueNotifier<String?> _submitErrorNotifier = ValueNotifier<String?>(
    null,
  );

  late final TextEditingController _descriptionController;

  static const List<String> _socialReportReasons = [
    'Sexual content',
    'Hate & harassment',
    'Violence or abuse',
    'Child safety',
    'Misinformation',
    'Suicide & self harm',
    'Undisclosed branded content',
    'Fraud and scams',
    'Regulated goods and services',
    'Other reasons',
  ];

  static const Color _backgroundColor = Colors.black;
  static const Color _containerColor = AppColors.reportCardBg;
  // static const Color _dividerColor = Color(0xFF202020);
  static const Color _infoCardColor = AppColors.reportInfoCardBg;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _submitLoadingNotifier.dispose();
    _submitErrorNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(top: false, bottom: false, child: _buildBody()),
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        // ------------------------------------------------------------
        // FIGMA STATUS BAR AREA
        // ------------------------------------------------------------
        SizedBox(height: 54.h),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ------------------------------------------------------
              // BACK BUTTON
              // ------------------------------------------------------
              Padding(
                padding: EdgeInsets.only(left: 20.w),
                child: ReportBackButton(
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),

              // ------------------------------------------------------
              // TITLE
              // IMPORTANT:
              // This is NOT an AppBar.
              // It sits below the back button.
              // ------------------------------------------------------
              SizedBox(height: 10.h),

              Center(
                child: AppText(
                  'Why are you\nreporting this ?',
                  textAlign: TextAlign.center,
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  height: 1.08,
                ),
              ),

              SizedBox(height: 18.h),

              // ------------------------------------------------------
              // INFORMATION CARD
              // 20px left/right according to Figma.
              // ------------------------------------------------------
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: const ReportInfoCard(color: _infoCardColor),
              ),

              SizedBox(height: 18.h),

              // ------------------------------------------------------
              // REPORT REASONS
              // ------------------------------------------------------
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.only(bottom: 24.h),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: _containerColor,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (
                            var i = 0;
                            i < _socialReportReasons.length;
                            i++
                          ) ...[
                            ReportReasonTile(
                              label: _socialReportReasons[i],
                              onTap: () =>
                                  _openReasonSheet(_socialReportReasons[i]),
                            ),

                            if (i != _socialReportReasons.length - 1)
                              Container(
                                height: 1.h,
                                margin: EdgeInsets.only(left: 16.w),
                                color: _containerColor,
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // ------------------------------------------------------------
        // FIGMA HOME INDICATOR AREA
        // ------------------------------------------------------------
        SizedBox(height: 34.h),
      ],
    );
  }

  void _openReasonSheet(String reason) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.black,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) {
        return SocialReportBottomSheet(
          reason: reason,
          isSubmittingNotifier: _submitLoadingNotifier,
          errorNotifier: _submitErrorNotifier,
          onSubmit: _submitReelReport,
        );
      },
    );
  }

  Reel? _findReportedReel(SocialReelProvider provider) {
    try {
      return provider.reels.firstWhere(
        (r) => r.realPostId == widget.realPostId,
      );
    } catch (_) {}

    final single = provider.singleReel;

    if (single?.realPostId == widget.realPostId) {
      return single;
    }

    return null;
  }

  Future<void> _submitReelReport(String reason, String description) async {
    if (_submitLoadingNotifier.value) {
      return;
    }

    final postId = widget.realPostId;
    final provider = context.read<SocialReelProvider>();

    _submitErrorNotifier.value = null;
    _submitLoadingNotifier.value = true;

    try {
      final response = await provider.createReelReport(
        realPostId: postId,
        typeOfIssue: reason,
        description: description.trim(),
      );

      if (!mounted) {
        return;
      }

      if (response == null) {
        _submitErrorNotifier.value =
            provider.error?.message ?? 'Failed to submit report';

        return;
      }

      final reel = _findReportedReel(provider);

      final creatorMongoId =
          widget.creatorMongoId ??
          response.data?.reportedUserMongoId ??
          reel?.creatorMongoId;

      final apiName = response.data?.reportedUserName;

      final username = (apiName?.isNotEmpty ?? false)
          ? apiName!
          : ((reel?.senderName?.isNotEmpty ?? false)
                ? reel!.senderName!
                : 'this user');

      String thumbnail = '';

      if (reel != null) {
        if (reel.coverImage.isNotEmpty) {
          thumbnail = reel.coverImage;
        } else if (reel.image.isNotEmpty) {
          thumbnail = reel.image.first;
        }
      }

      Navigator.of(context).pop();

      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) {
            return ReportSubmittedPage(
              realPostId: postId,
              username: username,
              thumbnailUrl: thumbnail,
              creatorMongoId: creatorMongoId,
              statusLabel: response.data?.statusLabel,
              reportId: response.data?.reelReportsId,
              reportedAt: response.data?.createdAt,
            );
          },
        ),
      );

      // -----------------------------------------------------------------------
      // DISPATCH NOTIFICATION
      // -----------------------------------------------------------------------
      final reportId = response.data?.reelReportsId;
      final currentUserId = context.read<ProfileProvider>().userProfile?.userId;

      if (reportId != null && currentUserId != null) {
        sl<ReportNotificationService>().dispatchReportNotification(
          recipientUserId: currentUserId,
          reportedUserName: username,
          reelReportsId: reportId,
          reviewStatus: response.data?.statusLabel,
        );
      }
    } finally {
      _submitLoadingNotifier.value = false;
    }
  }
}
