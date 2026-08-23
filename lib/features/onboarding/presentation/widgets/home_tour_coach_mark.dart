import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

import 'package:mr_amani_customer_app/features/onboarding/data/home_tour_storage.dart';
import 'package:mr_amani_customer_app/features/onboarding/presentation/utils/home_tour_keys.dart';

/// Builds and shows the first-run 5-step coach-mark tour over the home feed.
class HomeTourCoachMark {
  HomeTourCoachMark._();

  static void show(
    BuildContext context,
    HomeTourKeys keys, {
    VoidCallback? onDone,
    VoidCallback? onScrollHintStepAdvanced,
  }) {
    // The Follow and create buttons sit low on screen, so their tooltip
    // reads better above the target (arrow points down). The tab-bar items
    // sit at the very top, so their tooltip reads better below the target
    // (arrow points up). The scroll hint sits mid-screen with the target
    // naturally highlighted below it — no arrow needed.
    final steps = <_TourStep>[
      _TourStep(
        key: keys.scrollHintKey,
        align: ContentAlign.top,
        arrowDown: true,
        showArrow: false,
        text: 'Scroll down to discover more...',
        // The scroll-hint graphic should disappear as soon as the user
        // moves past this step, not linger for the rest of the tour.
        onAdvance: onScrollHintStepAdvanced,
      ),
      _TourStep(
        key: keys.followButtonKey,
        align: ContentAlign.top,
        arrowDown: true,
        text: 'Follow the creators to get more contents from them.',
      ),
      _TourStep(
        key: keys.exploreTabKey,
        align: ContentAlign.bottom,
        arrowDown: false,
        text: 'Explore more contents from here.',
      ),
      _TourStep(
        key: keys.trendingTabKey,
        align: ContentAlign.bottom,
        arrowDown: false,
        text: 'Find all the products that you may like from trending.',
      ),
      _TourStep(
        key: keys.createButtonKey,
        align: ContentAlign.top,
        arrowDown: true,
        text: 'Create new contents such as videos, audios, texts etc.',
        isLast: true,
      ),
    ];

    // Skip any step whose target isn't currently mounted (e.g. the Follow
    // button doesn't render for own/already-followed posts).
    final mountedSteps = steps
        .where((s) => s.key.currentContext != null)
        .toList();

    if (mountedSteps.isEmpty) {
      HomeTourStorage.markHomeTourSeen();
      onDone?.call();
      return;
    }

    final targets = mountedSteps
        .map((step) => _buildTarget(step))
        .toList(growable: false);

    // The tutorial_coach_mark package can invoke onFinish/onSkip from inside
    // its own build() (e.g. when it rebuilds past its last target), so
    // calling onDone synchronously here can trigger "setState called during
    // build". Defer to the next frame so callers' setState always lands
    // between frames instead of mid-build.
    void finishTour() {
      HomeTourStorage.markHomeTourSeen();
      WidgetsBinding.instance.addPostFrameCallback((_) => onDone?.call());
    }

    TutorialCoachMark(
      targets: targets,
      colorShadow: Colors.black,
      opacityShadow: 0.75,
      // Each tooltip has its own Skip/Next controls; hide the package's
      // default global skip button so there's only one on screen.
      hideSkip: true,
      onFinish: finishTour,
      onSkip: () {
        finishTour();
        return true;
      },
    ).show(context: context);
  }

  static TargetFocus _buildTarget(_TourStep step) {
    return TargetFocus(
      identify: step.text,
      keyTarget: step.key,
      shape: ShapeLightFocus.RRect,
      radius: 12,
      contents: [
        TargetContent(
          align: step.align,
          padding: EdgeInsets.zero,
          builder: (context, controller) => _TourTooltip(
            targetKey: step.key,
            text: step.text,
            arrowDown: step.arrowDown,
            showArrow: step.showArrow,
            isLast: step.isLast,
            onSkip: controller.skip,
            onNext: () {
              step.onAdvance?.call();
              controller.next();
            },
          ),
        ),
      ],
    );
  }
}

class _TourStep {
  const _TourStep({
    required this.key,
    required this.align,
    required this.arrowDown,
    required this.text,
    this.showArrow = true,
    this.isLast = false,
    this.onAdvance,
  });

  final GlobalKey key;
  final ContentAlign align;
  final bool arrowDown;
  final bool showArrow;
  final String text;
  final bool isLast;

  /// Fired when the user taps Next to leave this step (not on Skip).
  final VoidCallback? onAdvance;
}

/// Renders the tooltip card + direction arrow, horizontally positioned to
/// line up with [targetKey]'s actual on-screen center rather than the
/// screen's center (which is all `TutorialCoachMark` gives us by default for
/// top/bottom-aligned content).
class _TourTooltip extends StatelessWidget {
  const _TourTooltip({
    required this.targetKey,
    required this.text,
    required this.arrowDown,
    required this.isLast,
    required this.onSkip,
    required this.onNext,
    this.showArrow = true,
  });

  final GlobalKey targetKey;
  final String text;
  final bool arrowDown;
  final bool showArrow;
  final bool isLast;
  final VoidCallback onSkip;
  final VoidCallback onNext;

  static const double _sideMargin = 12;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = 240.w;
    final arrowWidth = 20.w;

    var targetCenterX = screenWidth / 2;
    final renderObject = targetKey.currentContext?.findRenderObject();
    if (renderObject is RenderBox && renderObject.attached) {
      final topLeft = renderObject.localToGlobal(Offset.zero);
      targetCenterX = topLeft.dx + renderObject.size.width / 2;
    }

    final minX = _sideMargin.w;
    final maxCardX = screenWidth - cardWidth - _sideMargin.w;
    final maxArrowX = screenWidth - arrowWidth - _sideMargin.w;

    final cardLeft = (targetCenterX - cardWidth / 2).clamp(minX, maxCardX);
    final arrowLeft = (targetCenterX - arrowWidth / 2).clamp(minX, maxArrowX);

    final arrow = Padding(
      padding: EdgeInsets.only(left: arrowLeft),
      child: Icon(
        arrowDown ? Icons.arrow_downward : Icons.arrow_upward,
        color: Colors.white,
        size: arrowWidth,
      ),
    );

    final card = Padding(
      padding: EdgeInsets.only(left: cardLeft),
      child: Container(
        width: cardWidth,
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: Colors.white.withValues(alpha: .18)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                height: 1.3,
              ),
            ),
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: onSkip,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                  ),
                  child: Text(
                    'Skip',
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: .8),
                    ),
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(18.r),
                  child: InkWell(
                    onTap: onNext,
                    borderRadius: BorderRadius.circular(18.r),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 18.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF2D78),
                        borderRadius: BorderRadius.circular(18.r),
                      ),
                      child: Text(
                        isLast ? 'Finish' : 'Next',
                        style: GoogleFonts.poppins(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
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

    if (!showArrow) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [card],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: arrowDown
          ? [card, SizedBox(height: 4.h), arrow]
          : [arrow, SizedBox(height: 4.h), card],
    );
  }
}
