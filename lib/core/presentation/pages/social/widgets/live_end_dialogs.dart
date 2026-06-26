import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/services/live_streaming_service.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// End-live confirmation and post-live download dialogs (Figma live flow).
class LiveEndDialogs {
  LiveEndDialogs._();

  /// Returns `true` when the host chooses "End now".
  /// Returns `true` when the host chooses "End now".
  static Future<bool> showEndLiveConfirmation(BuildContext context) async {
    final localizations = AppLocalizations.of(context)!;

    final result = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 14.w),
          child: Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: const Color(0xFF0D0D0D),
              borderRadius: BorderRadius.circular(28.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logout Icon
                Image.asset(
                  "assets/icons/live/logout.png",
                  width: 52.w,
                  height: 52.w,
                  color: const Color(0xFFFF453A),
                ),

                SizedBox(height: 22.h),

                Text(
                  localizations.translate('socialLiveEndTitle') ??
                      'End LIVE ?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),

                SizedBox(height: 10.h),

                Text(
                  localizations.translate('socialLiveEndSubtitle') ??
                      'Share your LIVE for getting more viewers.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),

                SizedBox(height: 30.h),

                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 56.h,
                        child: OutlinedButton(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(false),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: Colors.white.withOpacity(0.12),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18.r),
                            ),
                          ),
                          child: Text(
                            localizations.translate('cancel') ?? 'Cancel',
                            style: GoogleFonts.poppins(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 14.w),

                    Expanded(
                      child: SizedBox(
                        height: 56.h,
                        child: ElevatedButton(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF453A),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18.r),
                            ),
                          ),
                          child: Text(
                            localizations.translate('socialLiveEndNow') ??
                                'End now',
                            style: GoogleFonts.poppins(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    return result ?? false;
  }
  // /// Shows download dialog immediately; DELETE + download APIs run inside with a loader.
  // static Future<void> runAfterEndNowConfirmed(
  //   BuildContext context, {
  //   required Future<LiveRecordingSource> Function() prepareDownload,
  //   required Future<void> Function(LiveRecordingSource source) onDownload,
  // }) async {
  //   await SchedulerBinding.instance.endOfFrame;
  //   if (!context.mounted) return;
  //
  //   await showDialog<void>(
  //     context: context,
  //     useRootNavigator: true,
  //     barrierDismissible: false,
  //     builder: (dialogContext) => _PostLiveDownloadDialog(
  //       prepareDownload: prepareDownload,
  //       onDownload: onDownload,
  //     ),
  //   );
  // }
  static Future<void> runAfterEndNowConfirmed(
      BuildContext context, {
        required Future<LiveRecordingSource> Function() prepareDownload,
        required Future<void> Function(LiveRecordingSource source) onDownload,
      }) async {
    await SchedulerBinding.instance.endOfFrame;
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: const Color(0xFF2A2A2A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 28,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 50,
              ),
              const SizedBox(height: 16),
              const Text(
                'Live ended successfully',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text(
                  'Dismiss',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _PostLiveDownloadPhase { preparing, ready, failed }

class _PostLiveDownloadDialog extends StatefulWidget {
  const _PostLiveDownloadDialog({
    required this.prepareDownload,
    required this.onDownload,
  });

  final Future<LiveRecordingSource> Function() prepareDownload;
  final Future<void> Function(LiveRecordingSource source) onDownload;

  @override
  State<_PostLiveDownloadDialog> createState() => _PostLiveDownloadDialogState();
}

class _PostLiveDownloadDialogState extends State<_PostLiveDownloadDialog> {
  _PostLiveDownloadPhase _phase = _PostLiveDownloadPhase.preparing;
  LiveRecordingSource? _source;
  bool _isSavingToDevice = false;

  @override
  void initState() {
    super.initState();
    _runPrepare();
  }

  Future<void> _runPrepare() async {
    try {
      final source = await widget.prepareDownload();
      if (!mounted) return;
      setState(() {
        _source = source;
        // _phase = source.isDownloadReady
        //     ? _PostLiveDownloadPhase.ready
        //     : _PostLiveDownloadPhase.failed;
        _phase = _PostLiveDownloadPhase.ready;
      });
    } catch (e) {
      debugPrint('_PostLiveDownloadDialog: prepare failed: $e');
      if (!mounted) return;
      setState(() => _phase = _PostLiveDownloadPhase.failed);
    }
  }

  Future<void> _handleDownload() async {
    final source = _source;
    if (source == null || _isSavingToDevice) return;
    setState(() => _isSavingToDevice = true);
    try {
      await widget.onDownload(source);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isSavingToDevice = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final preparingText =
        localizations.translate('socialLivePreparingDownload') ??
            'Preparing your download link. Please wait…';
    final savedText =
        localizations.translate('socialLiveSavedMessage') ??
            'Your live session has been saved successfully. You can download it from here.';
    final failedText =
        localizations.translate('socialLiveDownloadPrepareFailed') ??
            'Could not prepare your download link. Please try again later.';

    return Dialog(
      backgroundColor: const Color(0xFF2A2A2A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 28.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_phase == _PostLiveDownloadPhase.preparing) ...[
              const ThemedLoader(useLightColor: true),
              SizedBox(height: 20.h),
              Text(
                preparingText,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  height: 1.45,
                ),
              ),
            ] else if (_phase == _PostLiveDownloadPhase.ready) ...[
              Text(
                savedText,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  height: 1.45,
                ),
              ),
              SizedBox(height: 24.h),
              SizedBox(
                width: double.infinity,
                height: 48.h,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24.r),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                    ),
                  ),
                  child: TextButton(
                    onPressed: _isSavingToDevice ? null : _handleDownload,
                    style: TextButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                    ),
                    child: _isSavingToDevice
                        ? SizedBox(
                            width: 22.w,
                            height: 22.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            localizations.translate('download') ?? 'Download',
                            style: GoogleFonts.poppins(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              TextButton(
                onPressed: _isSavingToDevice
                    ? null
                    : () => Navigator.of(context).pop(),
                child: Text(
                  localizations.translate('socialLiveDismiss') ?? 'Dismiss',
                  style: GoogleFonts.poppins(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ] else ...[
              // Icon(
              //   Icons.error_outline,
              //   color: Colors.white.withOpacity(0.85),
              //   size: 40.w,
              // ),
              // SizedBox(height: 16.h),
              // Text(
              //   failedText,
              //   textAlign: TextAlign.center,
              //   style: GoogleFonts.poppins(
              //     fontSize: 15.sp,
              //     fontWeight: FontWeight.w500,
              //     color: Colors.white,
              //     height: 1.45,
              //   ),
              // ),
              // SizedBox(height: 20.h),
              // TextButton(
              //   onPressed: () => Navigator.of(context).pop(),
              //   child: Text(
              //     localizations.translate('socialLiveDismiss') ?? 'Dismiss',
              //     style: GoogleFonts.poppins(
              //       fontSize: 15.sp,
              //       fontWeight: FontWeight.w500,
              //       color: Colors.white,
              //     ),
              //   ),
              // ),
              Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 40.w,
              ),
              SizedBox(height: 16.h),
              Text(
                'Live ended successfully.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  height: 1.45,
                ),
              ),
              SizedBox(height: 20.h),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(
                  'Dismiss',
                  style: GoogleFonts.poppins(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w500,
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
