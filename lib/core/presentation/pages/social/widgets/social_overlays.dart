import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/effects_bottom_sheet.dart'
    show EffectItem;

/// Visual overlays for SocialCreatePage (grid, AR/beauty/puppy/generic effect overlays).
class SocialOverlays extends StatelessWidget {
  const SocialOverlays({
    super.key,
    required this.showGrid,
    required this.isArEffectSelected,
    required this.isBeautyEffectSelected,
    required this.isRainyEffectSelected,
    required this.isPuppyEffectSelected,
    required this.selectedEffect,
    required this.isCaptured,
    required this.arEffectOverlayPath,
    required this.arEffectCapturedOverlayPath,
    required this.beautyEffectOverlayPath,
    required this.rainyEffectOverlayPath,
    required this.puppyMainImagePath,
  });

  final bool showGrid;
  final bool isArEffectSelected;
  final bool isBeautyEffectSelected;
  final bool isRainyEffectSelected;
  final bool isPuppyEffectSelected;
  final EffectItem? selectedEffect;
  final bool isCaptured;
  final String arEffectOverlayPath;
  final String arEffectCapturedOverlayPath;
  final String beautyEffectOverlayPath;
  final String rainyEffectOverlayPath;
  final String puppyMainImagePath;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (showGrid) const _CameraGridOverlay(),
        if (isArEffectSelected)
          Positioned(
            left: 19.w,
            top: 418.h,
            child: Image.asset(
              arEffectOverlayPath,
              width: 341.w,
              height: 126.h,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 341.w,
                height: 126.h,
                color: const Color(0xFF2A2A2A),
              ),
            ),
          ),
        if (isArEffectSelected && isCaptured)
          Positioned(
            left: -57.w,
            top: 368.h,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..rotateX(3.14159)
                ..rotateY(3.14159)
                ..scale(1.0, -1.0),
              child: Image.asset(
                arEffectCapturedOverlayPath,
                width: 513.w,
                height: 191.h,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 513.w,
                  height: 191.h,
                  color: Colors.transparent,
                ),
              ),
            ),
          ),
        if (isBeautyEffectSelected)
          Positioned.fill(
            child: Image.asset(
              beautyEffectOverlayPath,
              fit: BoxFit.cover,
              color: Colors.white,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: Colors.transparent),
            ),
          ),
        if (isRainyEffectSelected)
          Positioned.fill(
            child: Image.asset(
              rainyEffectOverlayPath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: Colors.transparent),
            ),
          ),
        if (isPuppyEffectSelected)
          Positioned.fill(
            left: 20.w,
            right: 0.w,
            bottom: 70.h,
            child: Image.asset(
              puppyMainImagePath,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  Container(color: Colors.transparent),
            ),
          ),
        if (selectedEffect != null &&
            selectedEffect!.imagePath.isNotEmpty &&
            !isArEffectSelected &&
            !isBeautyEffectSelected &&
            !isRainyEffectSelected &&
            !isPuppyEffectSelected &&
            selectedEffect!.id != 'collaboration')
          Positioned(
            left: 100.w,
            right: 100.w,
            bottom: 200.h,
            child: Container(
              height: 130.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14.r),
                child: Image.asset(
                  selectedEffect!.id == 'vote'
                      ? 'assets/images/social/effect_vote_filter.png'
                      : selectedEffect!.id == 'puppy'
                          ? 'assets/images/social/effect_puppy.png'
                          : selectedEffect!.imagePath,
                  errorBuilder: (context, error, stackTrace) =>
                      Container(color: const Color(0xFF2A2A2A)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// 3x3 Grid Overlay for camera viewfinder
class _CameraGridOverlay extends StatelessWidget {
  const _CameraGridOverlay();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(child: CustomPaint(painter: _GridPainter()));
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.cameraGridLine
      ..strokeWidth = 1.w
      ..style = PaintingStyle.stroke;

    final verticalSpacing = size.width / 3;
    canvas.drawLine(
      Offset(verticalSpacing, 0),
      Offset(verticalSpacing, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(verticalSpacing * 2, 0),
      Offset(verticalSpacing * 2, size.height),
      paint,
    );

    final horizontalSpacing = size.height / 3;
    canvas.drawLine(
      Offset(0, horizontalSpacing),
      Offset(size.width, horizontalSpacing),
      paint,
    );
    canvas.drawLine(
      Offset(0, horizontalSpacing * 2),
      Offset(size.width, horizontalSpacing * 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


