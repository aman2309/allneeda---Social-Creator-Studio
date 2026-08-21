import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/features/support/presentation/providers/feedback_provider.dart';
import 'package:provider/provider.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final TextEditingController _feedbackController = TextEditingController();
  late FeedbackProvider _feedbackProvider;

  final List<_MoodOption> _moods = const [
    _MoodOption(
      label: 'Terrible',
      icon: Icons.sentiment_very_dissatisfied,
      highlightColor: Color(0xFFEB5757),
    ),
    _MoodOption(
      label: 'Bad',
      icon: Icons.sentiment_dissatisfied,
      highlightColor: Color(0xFFF2994A),
    ),
    _MoodOption(
      label: 'Okay',
      icon: Icons.sentiment_neutral,
      highlightColor: Color(0xFFF2C94C),
    ),
    _MoodOption(
      label: 'Good',
      icon: Icons.sentiment_satisfied_alt,
      highlightColor: AppColors.promotionGreen,
    ),
    _MoodOption(
      label: 'Amazing',
      icon: Icons.sentiment_very_satisfied,
      highlightColor: Color(0xFF2F80ED),
    ),
  ];

  int _selectedMoodIndex = 3;
  int _rating = 0;

  @override
  void initState() {
    super.initState();
    _feedbackProvider = di.sl<FeedbackProvider>();
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _submitFeedback() async {
    // Validation
    if (_feedbackController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write your feedback'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please give a rating'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Get selected mood
    final selectedMood = _moods[_selectedMoodIndex].label;

    // Create title with mood and rating
    final title = '$selectedMood - ${_rating} star${_rating > 1 ? 's' : ''}';

    // Submit feedback
    final success = await _feedbackProvider.submitFeedback(
      title: title,
      description: _feedbackController.text.trim(),
      status: true,
    );

    if (!mounted) return;

    if (success) {
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Feedback submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      // Clear form
      _feedbackController.clear();
      setState(() {
        _selectedMoodIndex = 3;
        _rating = 0;
      });

      // Pop back after a short delay
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          context.pop();
        }
      });
    } else {
      // Show error message
      final errorMessage =
          _feedbackProvider.error?.message ?? 'Failed to submit feedback';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _feedbackProvider,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 16.h),
                Row(
                  children: [
                    SizedBox(
                      width: 40.w,
                      height: 40.w,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12.r),
                          onTap: () => context.pop(),
                          child: Icon(
                            Icons.arrow_back_ios_new,
                            size: 20.w,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          'Feedback',
                          style: AppTypography.h4.copyWith(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.lightBlack,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 40.w),
                  ],
                ),
                SizedBox(height: 24.h),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 20.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F3F3),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'How do you feel?',
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF494B4B),
                                ),
                              ),
                              SizedBox(height: 12.h),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: List.generate(_moods.length, (
                                    index,
                                  ) {
                                    final option = _moods[index];
                                    final isSelected =
                                        _selectedMoodIndex == index;
                                    return Padding(
                                      padding: EdgeInsets.only(
                                        right: index == _moods.length - 1
                                            ? 0
                                            : 10.w,
                                      ),
                                      child: _MoodTile(
                                        option: option,
                                        isSelected: isSelected,
                                        onTap: () => setState(
                                          () => _selectedMoodIndex = index,
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                              SizedBox(height: 24.h),
                              Text(
                                'Feedback',
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF494B4B),
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Container(
                                height: 110.h,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(9.r),
                                  border: Border.all(
                                    color: AppColors.brandRed,
                                    width: 1.w,
                                  ),
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 12.h,
                                ),
                                child: TextField(
                                  controller: _feedbackController,
                                  maxLines: null,
                                  decoration: InputDecoration(
                                    hintText: 'Write your feedback here',
                                    border: InputBorder.none,
                                    hintStyle: TextStyle(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFFB3B3B3),
                                    ),
                                  ),
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              SizedBox(height: 24.h),
                              Text(
                                'Give a ratings (Out 5)',
                                style: AppTypography.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF494B4B),
                                ),
                              ),
                              SizedBox(height: 12.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: List.generate(5, (index) {
                                  final ratingIndex = index + 1;
                                  final isFilled = ratingIndex <= _rating;
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      right: index == 4 ? 0 : 14.w,
                                    ),
                                    child: IconButton(
                                      onPressed: () =>
                                          setState(() => _rating = ratingIndex),
                                      padding: EdgeInsets.zero,
                                      constraints: BoxConstraints.tight(
                                        Size(32.w, 32.w),
                                      ),
                                      icon: Icon(
                                        isFilled
                                            ? Icons.star_rounded
                                            : Icons.star_outline_rounded,
                                        size: 30.w,
                                        color: isFilled
                                            ? AppColors.brandRed
                                            : const Color(0xFFBDBDBD),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 32.h),
                        Consumer<FeedbackProvider>(
                          builder: (context, provider, _) {
                            return SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: provider.isSubmitting
                                    ? null
                                    : _submitFeedback,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.brandRed,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(vertical: 16.h),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15.r),
                                  ),
                                  elevation: 4,
                                  shadowColor: const Color(
                                    0xFF000000,
                                  ).withValues(alpha: 0.25),
                                ),
                                child: provider.isSubmitting
                                    ? SizedBox(
                                        height: 20.h,
                                        width: 20.w,
                                        child: const ThemedLoader(
                                          useLightColor: true,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        'Rate Now',
                                        style: AppTypography.bodySmall.copyWith(
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 24.h),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MoodOption {
  const _MoodOption({
    required this.label,
    required this.icon,
    required this.highlightColor,
  });

  final String label;
  final IconData icon;
  final Color highlightColor;
}

class _MoodTile extends StatelessWidget {
  const _MoodTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final _MoodOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64.w,
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? option.highlightColor : Colors.white,
          borderRadius: BorderRadius.circular(6.r),
          border: Border.all(
            color: isSelected ? option.highlightColor : const Color(0xFFB7B7B7),
            width: 1.w,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: option.highlightColor.withValues(alpha: 0.32),
                blurRadius: 12.r,
                offset: Offset(0, 8.h),
              ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              option.icon,
              size: 28.w,
              color: isSelected ? Colors.white : option.highlightColor,
            ),
            SizedBox(height: 6.h),
            Text(
              option.label,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 9.sp,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF494B4B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
