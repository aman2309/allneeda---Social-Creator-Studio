import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_background_effect.dart';
import 'package:mr_amani_customer_app/features/live/domain/repositories/live_streaming_repository.dart';
import 'package:mr_amani_customer_app/features/live/presentation/constants/live_background_effect_options.dart';

enum _BackgroundEffectTab { presets, colors }

/// Host-only chrome for choosing a virtual background (blur or solid color),
/// applied live to the existing Agora video pipeline via
/// [LiveStreamingRepository.setBackgroundEffect].
///
/// This is rendered as an overlay inside the Live host screen's existing
/// Stack (see [SocialLiveWithVideoView]), directly above the same camera
/// preview widget the host screen already shows — it never creates its own
/// [AgoraVideoView]/[VideoViewController]. Agora ties a local video view's
/// disposal to the shared native render surface for that uid, so a second
/// view for the same camera feed would tear down the host screen's own
/// preview when this one closes; reusing the single existing preview avoids
/// that entirely.
class LiveBackgroundEffectsOverlay extends StatefulWidget {
  const LiveBackgroundEffectsOverlay({
    super.key,
    required this.liveStreamingService,
    required this.onClose,
  });

  final LiveStreamingRepository liveStreamingService;

  /// Called when the overlay should be dismissed (both X and Done).
  final VoidCallback onClose;

  @override
  State<LiveBackgroundEffectsOverlay> createState() =>
      _LiveBackgroundEffectsOverlayState();
}

class _LiveBackgroundEffectsOverlayState
    extends State<LiveBackgroundEffectsOverlay> {
  late final LiveBackgroundEffectSelection _selectionBeforeOpen =
      widget.liveStreamingService.currentBackgroundEffect;
  late LiveBackgroundEffectSelection _current = _selectionBeforeOpen;
  _BackgroundEffectTab _activeTab = _BackgroundEffectTab.presets;
  bool _isApplying = false;

  String get _currentLabel {
    if (_current.type == LiveBackgroundEffectType.color) {
      for (final option in kLiveBackgroundColorOptions) {
        if (option.swatch?.toARGB32() == _current.color?.toARGB32()) {
          return option.label;
        }
      }
      return 'Color';
    }
    for (final option in kLiveBackgroundPresetOptions) {
      if (option.type == _current.type) return option.label;
    }
    return 'None';
  }

  Future<void> _select(LiveBackgroundEffectSelection selection) async {
    if (_isApplying || selection == _current) return;
    setState(() => _isApplying = true);
    final applied = await widget.liveStreamingService.setBackgroundEffect(
      selection,
    );
    if (!mounted) return;
    setState(() {
      _isApplying = false;
      if (applied) _current = selection;
    });
    if (!applied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Background effects are not supported on this device.'),
        ),
      );
    }
  }

  Future<void> _handleCancel() async {
    if (_current != _selectionBeforeOpen) {
      await widget.liveStreamingService.setBackgroundEffect(
        _selectionBeforeOpen,
      );
    }
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    // SizedBox.expand forces this Stack to claim the full available size.
    // Without it, since the top-row SafeArea below is the Stack's only
    // non-Positioned child, the Stack would size itself to that row's small
    // natural height instead of the screen — collapsing everything (X, tabs,
    // Done, and the bottom-anchored swatches/tabs) into a thin band at top.
    return SizedBox.expand(
      child: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _TranslucentCircleButton(
                    icon: Icons.close,
                    onTap: _handleCancel,
                  ),
                  _DoneButton(onTap: widget.onClose),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(bottom: 16.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Text(
                        _currentLabel,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    SizedBox(
                      height: 76.h,
                      child: _activeTab == _BackgroundEffectTab.presets
                          ? _buildPresetsRow()
                          : _buildColorsRow(),
                    ),
                    SizedBox(height: 18.h),
                    _buildTabs(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetsRow() {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      itemCount: kLiveBackgroundPresetOptions.length,
      separatorBuilder: (_, _) => SizedBox(width: 16.w),
      itemBuilder: (context, index) {
        final option = kLiveBackgroundPresetOptions[index];
        final selection = switch (option.type) {
          LiveBackgroundEffectType.blur =>
            const LiveBackgroundEffectSelection.blur(),
          LiveBackgroundEffectType.strongBlur =>
            const LiveBackgroundEffectSelection.strongBlur(),
          _ => const LiveBackgroundEffectSelection.none(),
        };
        final selected = _current.type == option.type;
        return GestureDetector(
          onTap: () => _select(selection),
          child: _SelectionRing(
            selected: selected,
            child: Icon(option.icon, color: Colors.black87, size: 22.w),
          ),
        );
      },
    );
  }

  Widget _buildColorsRow() {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      itemCount: kLiveBackgroundColorOptions.length,
      separatorBuilder: (_, _) => SizedBox(width: 16.w),
      itemBuilder: (context, index) {
        final option = kLiveBackgroundColorOptions[index];
        final swatch = option.swatch;
        final selection = swatch == null
            ? const LiveBackgroundEffectSelection.none()
            : LiveBackgroundEffectSelection.color(swatch);
        final selected = swatch == null
            ? _current.type == LiveBackgroundEffectType.none
            : _current.type == LiveBackgroundEffectType.color &&
                  _current.color?.toARGB32() == swatch.toARGB32();
        return GestureDetector(
          onTap: () => _select(selection),
          child: _SelectionRing(
            selected: selected,
            fillColor: swatch,
            child: swatch == null
                ? Icon(Icons.remove, color: Colors.black45, size: 20.w)
                : null,
          ),
        );
      },
    );
  }

  Widget _buildTabs() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _TabPill(
          label: 'Presets',
          selected: _activeTab == _BackgroundEffectTab.presets,
          onTap: () =>
              setState(() => _activeTab = _BackgroundEffectTab.presets),
        ),
        SizedBox(width: 12.w),
        _TabPill(
          label: 'Colors',
          selected: _activeTab == _BackgroundEffectTab.colors,
          onTap: () => setState(() => _activeTab = _BackgroundEffectTab.colors),
        ),
      ],
    );
  }
}

/// A circular swatch/icon with an optional outer selection ring, matching the
/// reference design's "target" style: a gap between the ring and the fill.
class _SelectionRing extends StatelessWidget {
  const _SelectionRing({required this.selected, this.fillColor, this.child});

  final bool selected;
  final Color? fillColor;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60.w,
      height: 60.w,
      padding: EdgeInsets.all(selected ? 3.w : 0),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: selected ? Border.all(color: Colors.black, width: 2) : null,
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fillColor ?? Colors.white,
        ),
        child: child == null ? null : Center(child: child),
      ),
    );
  }
}

class _TranslucentCircleButton extends StatelessWidget {
  const _TranslucentCircleButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withValues(alpha: 0.35),
        ),
        child: Icon(icon, color: Colors.white, size: 20.w),
      ),
    );
  }
}

class _DoneButton extends StatelessWidget {
  const _DoneButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Text(
          'Done',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: selected ? AppColors.socialPrimaryAction : Colors.transparent,
          borderRadius: BorderRadius.circular(20.r),
          border: selected
              ? null
              : Border.all(color: Colors.white.withValues(alpha: 0.5)),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            color: selected ? Colors.white : Colors.white70,
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
