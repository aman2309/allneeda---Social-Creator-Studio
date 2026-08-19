import 'package:flutter/material.dart';

/// The gradient "a" glyph badge used across onboarding slides.
class OnboardingLogoGlyph extends StatelessWidget {
  const OnboardingLogoGlyph({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/onboarding/onboarding_logo_badge.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
