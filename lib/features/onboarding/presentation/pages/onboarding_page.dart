import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/features/onboarding/presentation/widgets/onboarding_logo_glyph.dart';
import 'package:mr_amani_customer_app/features/onboarding/presentation/widgets/onboarding_screen_widget.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.heroBuilder,
    this.centerText = false,
  });

  final String title;
  final String description;
  final String buttonLabel;
  final WidgetBuilder heroBuilder;
  final bool centerText;
}

/// Marketing onboarding carousel shown before interest selection.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static final List<_OnboardingSlide> _slides = [
    _OnboardingSlide(
      title: 'Dive into the vibe.',
      description:
          'Explore a endless feed of moments, trends, and stories tailored just for you.',
      buttonLabel: 'Next',
      heroBuilder: (context) => const _CollageHero(),
    ),
    _OnboardingSlide(
      title: 'Create without limits.',
      description:
          'Capture, edit, and share your world with powerful, effortless tools.',
      buttonLabel: 'Next',
      heroBuilder: (context) => const _SelfieHero(),
    ),
    _OnboardingSlide(
      title: 'Everything in one place',
      description:
          'From grocery shopping to micro services, get everything in one place.',
      buttonLabel: 'Lets get started',
      heroBuilder: (context) => const _PlaceholderHero(),
      centerText: true,
    ),
  ];

  void _goToInterestSelection() => context.go(AppRoutes.interestSelection);

  void _onNext(int index) {
    if (index == _slides.length - 1) {
      _goToInterestSelection();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: PageView.builder(
          controller: _pageController,
          itemCount: _slides.length,
          onPageChanged: (index) => setState(() => _currentPage = index),
          itemBuilder: (context, index) {
            final slide = _slides[index];
            return OnboardingScreenWidget(
              hero: slide.heroBuilder(context),
              title: slide.title,
              description: slide.description,
              buttonLabel: slide.buttonLabel,
              onNext: () => _onNext(index),
              onSkip: _goToInterestSelection,
              currentPage: _currentPage,
              totalPages: _slides.length,
              centerText: slide.centerText,
            );
          },
        ),
      ),
    );
  }
}

class _CollageHero extends StatelessWidget {
  const _CollageHero();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: AspectRatio(
            aspectRatio: 514 / 512,
            child: Image.asset(
              'assets/images/onboarding/onboarding_slide1_collage.webp',
              fit: BoxFit.contain,
            ),
          ),
        ),
        Positioned(top: 340.h, child: const OnboardingLogoGlyph(size: 88)),
      ],
    );
  }
}

class _SelfieHero extends StatelessWidget {
  const _SelfieHero();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(24.r)),
      child: Image.asset(
        'assets/images/onboarding/onboarding_slide2_selfie.png',
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }
}

class _PlaceholderHero extends StatelessWidget {
  const _PlaceholderHero();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(24.r)),
      child: Image.asset(
        'assets/images/onboarding/onboarding_slide3.png',
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }
}
