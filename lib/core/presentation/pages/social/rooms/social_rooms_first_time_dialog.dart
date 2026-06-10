import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../localization/app_localizations.dart';
import '../../../../utils/social_rooms_storage.dart';

/// First-time dialog shown when user visits Social Rooms page for the first time
class SocialRoomsFirstTimeDialog extends StatelessWidget {
  const SocialRoomsFirstTimeDialog({super.key});

  /// Show the dialog (always shows, regardless of previous state)
  static Future<void> show(BuildContext context) async {
    try {
      // Add a delay to ensure the widget tree is fully built and rendered
      await Future.delayed(const Duration(milliseconds: 500));

      if (!context.mounted) return;

      // Show the dialog and wait for it to be dismissed
      await showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (dialogContext) => const SocialRoomsFirstTimeDialog(),
      );
    } catch (e) {
      // If there's an error, log it
      debugPrint('Error showing SocialRoomsFirstTimeDialog: $e');
    }
  }

  /// Show the dialog if it hasn't been shown before
  static Future<void> showIfNeeded(BuildContext context) async {
    try {
      // Add a delay to ensure the widget tree is fully built and rendered
      await Future.delayed(const Duration(milliseconds: 500));

      if (!context.mounted) return;

      final hasBeenShown = await SocialRoomsStorage.hasDialogBeenShown();
      if (hasBeenShown) return;

      if (!context.mounted) return;

      // Show the dialog and wait for it to be dismissed
      await showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (dialogContext) => const SocialRoomsFirstTimeDialog(),
      );

      // Only mark as shown after dialog is dismissed (if context is still mounted)
      if (context.mounted) {
        await SocialRoomsStorage.setDialogShown();
      }
    } catch (e) {
      // If there's an error, don't mark as shown so it can be retried
      debugPrint('Error showing SocialRoomsFirstTimeDialog: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 10.w),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 390.w, maxHeight: 188.h),
        child: Container(
          width: 390.w,
          height: 188.h,
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(30.r),
          ),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.only(top: 25.h, right: 22.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _DismissButton(onTap: () => Navigator.of(context).pop()),
                  ],
                ),
              ),
              SizedBox(height: 20.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 19.w),
                child: SizedBox(
                  width: 352.w,
                  child: _DialogText(localizations: localizations),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DismissButton extends StatelessWidget {
  const _DismissButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30.w,
        height: 30.w,
        decoration: BoxDecoration(
          color: const Color(0xFF38383A),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Icon(Icons.close, color: Colors.white, size: 12.752.w),
        ),
      ),
    );
  }
}

class _DialogText extends StatelessWidget {
  const _DialogText({required this.localizations});

  final AppLocalizations localizations;

  @override
  Widget build(BuildContext context) {
    final text =
        localizations.translate('socialRoomsFirstTimeDialogMessage') ??
        'You currently have 8K followers. Once you reach 10K followers, your account will become eligible for monetization. Good luck @team-showtok.';

    return _GradientText(
      text: text,
      style: GoogleFonts.inter(
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
        color: Colors.white,
        height: 1.0,
      ),
      gradientColors: const [Color(0xFFFF467E), Color(0xFFFF9557)],
      gradientWords: ['8K', '10K'],
    );
  }
}

class _GradientText extends StatelessWidget {
  const _GradientText({
    required this.text,
    required this.style,
    required this.gradientColors,
    required this.gradientWords,
  });

  final String text;
  final TextStyle style;
  final List<Color> gradientColors;
  final List<String> gradientWords;

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    final regex = RegExp(r'\b(8K|10K)\b');
    int lastIndex = 0;

    for (final match in regex.allMatches(text)) {
      // Add text before the match
      if (match.start > lastIndex) {
        spans.add(
          TextSpan(text: text.substring(lastIndex, match.start), style: style),
        );
      }

      // Add gradient text for the match
      final matchedText = match.group(0)!;
      spans.add(
        WidgetSpan(
          child: ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: gradientColors,
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ).createShader(bounds),
            child: Text(
              matchedText,
              style: style.copyWith(
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
        ),
      );

      lastIndex = match.end;
    }

    // Add remaining text
    if (lastIndex < text.length) {
      spans.add(TextSpan(text: text.substring(lastIndex), style: style));
    }

    return Text.rich(
      TextSpan(children: spans),
      textAlign: TextAlign.center,
      style: style,
    );
  }
}
