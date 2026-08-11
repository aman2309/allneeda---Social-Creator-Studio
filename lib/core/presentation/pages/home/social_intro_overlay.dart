import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Intro phases: full-screen scroll → arrow to Live → arrow to Services.
enum SocialIntroPhase { idle, scroll, live, services, done }

/// First-time social tour controller (visual only, no text / skip).
class SocialIntroShowcase {
  SocialIntroShowcase._();

  static final GlobalKey liveKey = GlobalKey(debugLabel: 'intro_live');
  static final GlobalKey servicesKey = GlobalKey(debugLabel: 'intro_services');

  static final ValueNotifier<SocialIntroPhase> phase =
      ValueNotifier(SocialIntroPhase.idle);

  static Future<bool> shouldShow() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(AppConstants.socialIntroShownKey) ?? false);
  }

  static Future<void> markShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.socialIntroShownKey, true);
  }

  static Future<void> maybeStart() async {
    final show = await shouldShow();
    if (!show) {
      phase.value = SocialIntroPhase.idle;
      return;
    }
    phase.value = SocialIntroPhase.scroll;
  }

  /// After one upward scroll — remove scroll UI and point to Live.
  static void onScrolled() {
    if (phase.value != SocialIntroPhase.scroll) return;
    phase.value = SocialIntroPhase.live;
  }

  /// User opened Live — point to Services next.
  static void onLiveOpened() {
    if (phase.value != SocialIntroPhase.live) return;
    phase.value = SocialIntroPhase.services;
  }

  /// User opened Services — finish tour.
  static void onServicesOpened() {
    if (phase.value != SocialIntroPhase.services) return;
    phase.value = SocialIntroPhase.done;
    markShown();
  }

  static void reset() {
    phase.value = SocialIntroPhase.idle;
  }

  static bool get isActive =>
      phase.value == SocialIntroPhase.scroll ||
      phase.value == SocialIntroPhase.live ||
      phase.value == SocialIntroPhase.services;
}

/// Full-screen large swipe-up hint. Removed after one scroll.
class SocialIntroScrollHint extends StatefulWidget {
  const SocialIntroScrollHint({super.key, this.onScrolled});

  final VoidCallback? onScrolled;

  @override
  State<SocialIntroScrollHint> createState() => _SocialIntroScrollHintState();
}

class _SocialIntroScrollHintState extends State<SocialIntroScrollHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _advanced = false;
  double _dragDistance = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _tryAdvance() {
    if (_advanced) return;
    _advanced = true;
    widget.onScrolled?.call();
  }

  @override
  Widget build(BuildContext context) {
    final iconSize = 140.sp;

    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: (_) => _dragDistance = 0,
        onVerticalDragUpdate: (details) {
          if (details.delta.dy < 0) {
            _dragDistance += -details.delta.dy;
            if (_dragDistance > 36) _tryAdvance();
          }
        },
        onVerticalDragEnd: (details) {
          final v = details.primaryVelocity ?? 0;
          if (v < -60 || _dragDistance > 24) _tryAdvance();
        },
        child: SizedBox.expand(
          child: Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, -32 * _controller.value),
                  child: child,
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.keyboard_arrow_up_rounded,
                    size: iconSize,
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                  Transform.translate(
                    offset: Offset(0, -36.sp),
                    child: Icon(
                      Icons.keyboard_arrow_up_rounded,
                      size: iconSize,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                  Transform.translate(
                    offset: Offset(0, -72.sp),
                    child: Icon(
                      Icons.keyboard_arrow_up_rounded,
                      size: iconSize,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bouncing arrow that points at a target [GlobalKey] (Live or Services).
class SocialIntroArrowPointer extends StatefulWidget {
  const SocialIntroArrowPointer({
    required this.targetKey,
    required this.pointUp,
    super.key,
  });

  final GlobalKey targetKey;

  /// True = arrow below target pointing up (Live).
  /// False = arrow above target pointing down (Services).
  final bool pointUp;

  @override
  State<SocialIntroArrowPointer> createState() =>
      _SocialIntroArrowPointerState();
}

class _SocialIntroArrowPointerState extends State<SocialIntroArrowPointer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Offset? _anchor;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void didUpdateWidget(covariant SocialIntroArrowPointer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetKey != widget.targetKey) {
      // Drop the old target's position immediately instead of leaving the
      // arrow frozen there — e.g. the Services target is hidden while the
      // Live tab is full-screen, so re-measuring will never succeed and
      // the stale "Live" anchor must not linger as a "Services" arrow.
      _anchor = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _measure() {
    final ctx = widget.targetKey.currentContext;
    if (ctx == null || !mounted) return;
    final targetBox = ctx.findRenderObject() as RenderBox?;
    if (targetBox == null || !targetBox.hasSize) return;

    final stackBox = context.findRenderObject() as RenderBox?;
    if (stackBox == null || !stackBox.hasSize) return;

    final globalOrigin = targetBox.localToGlobal(Offset.zero);
    final size = targetBox.size;
    final globalAnchor = Offset(
      globalOrigin.dx + size.width / 2,
      widget.pointUp ? globalOrigin.dy + size.height : globalOrigin.dy,
    );
    final localAnchor = stackBox.globalToLocal(globalAnchor);

    if (_anchor != null &&
        (_anchor! - localAnchor).distance < 1) {
      return;
    }
    setState(() => _anchor = localAnchor);
  }

  @override
  Widget build(BuildContext context) {
    // Re-measure after layout changes.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _measure();
    });

    if (_anchor == null) return const SizedBox.shrink();

    final bounce = 14.0 * _controller.value;
    final arrowSize = 72.sp;
    final top = widget.pointUp
        ? _anchor!.dy + 8 + bounce
        : _anchor!.dy - arrowSize - 8 - bounce;

    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            left: _anchor!.dx - arrowSize / 2,
            top: top,
            child: Icon(
              widget.pointUp
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
              size: arrowSize,
              color: Colors.white,
              shadows: const [
                Shadow(
                  color: Colors.black54,
                  blurRadius: 12,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Root overlay that switches scroll / Live arrow / Services arrow.
class SocialIntroOverlayLayer extends StatelessWidget {
  const SocialIntroOverlayLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<SocialIntroPhase>(
      valueListenable: SocialIntroShowcase.phase,
      builder: (context, phase, _) {
        switch (phase) {
          case SocialIntroPhase.scroll:
            return SocialIntroScrollHint(
              onScrolled: SocialIntroShowcase.onScrolled,
            );
          case SocialIntroPhase.live:
            return SocialIntroArrowPointer(
              targetKey: SocialIntroShowcase.liveKey,
              pointUp: true,
            );
          case SocialIntroPhase.services:
            return SocialIntroArrowPointer(
              targetKey: SocialIntroShowcase.servicesKey,
              pointUp: false,
            );
          case SocialIntroPhase.idle:
          case SocialIntroPhase.done:
            return const SizedBox.shrink();
        }
      },
    );
  }
}

/// Wraps a target so the arrow can locate it (no showcase text).
class SocialIntroTargetAnchor extends StatelessWidget {
  const SocialIntroTargetAnchor({
    required this.anchorKey,
    required this.child,
    super.key,
  });

  final GlobalKey anchorKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: anchorKey,
      child: child,
    );
  }
}
