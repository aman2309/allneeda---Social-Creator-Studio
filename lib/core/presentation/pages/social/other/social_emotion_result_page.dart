import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/models/social_create_models.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/effects_bottom_sheet.dart';

/// Page showing emotion analysis result with manual override and visibility
class SocialEmotionResultPage extends StatefulWidget {
  const SocialEmotionResultPage({
    super.key,
    this.emotionData,
    this.capturedImagePath,
  });

  final EmotionData? emotionData;
  final String? capturedImagePath;

  @override
  State<SocialEmotionResultPage> createState() =>
      _SocialEmotionResultPageState();
}

class _SocialEmotionResultPageState extends State<SocialEmotionResultPage> {
  late EmotionLabel _selectedEmotion;
  final EmotionVisibility _visibility = EmotionVisibility.public;

  static const String _backgroundImagePath =
      'assets/images/social/emotions_background.webp';

  static const Map<EmotionLabel, String> _emotionDescriptions = {
    EmotionLabel.happy:
        'Your words and tone suggest excitement and happiness. You seem motivated and ready for the day',
    EmotionLabel.sad:
        'It\'s okay to feel low sometimes. Sharing how you feel can help.',
    EmotionLabel.neutral: 'You seem calm and balanced right now.',
    EmotionLabel.mixed:
        'You\'re feeling a mix of emotions. That\'s completely valid.',
  };

  @override
  void initState() {
    super.initState();
    _selectedEmotion = widget.emotionData?.emotion ?? EmotionLabel.mixed;
  }

  String get _emotionTitle => _selectedEmotion.displayName;

  String get _emotionDescription =>
      _emotionDescriptions[_selectedEmotion] ??
      _emotionDescriptions[EmotionLabel.mixed]!;

  void _navigateToCreatePost() {
    final images = <SelectedImage>[];
    if (widget.capturedImagePath != null &&
        widget.capturedImagePath!.isNotEmpty) {
      images.add(
        SelectedImage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          path: widget.capturedImagePath!,
        ),
      );
    }
    context.pushNamed(
      'socialCreatePost',
      extra: <String, dynamic>{
        'images': images,
        'videos': <SelectedVideo>[],
        'postMode': SocialPostMode.emotions,
        'emotionTag': _selectedEmotion.value,
        'caption': widget.emotionData?.text ?? '',
        'emotionVisibility': _visibility.value,
        'effect': const EffectItem(
          id: 'emotions',
          name: 'Emotions',
          imagePath: 'assets/images/social/effect_emotions.webp',
        ),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          image: DecorationImage(
            image: AssetImage(_backgroundImagePath),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          color: Colors.black.withValues(alpha: 0.3),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 0.h, 20.w, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: Container(
                          width: 40.w,
                          height: 40.w,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(1000.r),
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 20.w,
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        'Share Emotions',
                        style: GoogleFonts.roboto(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          letterSpacing: 0,
                          height: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 1.sh * 0.08),
                Expanded(
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 20.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E0E0E),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16.r),
                        topRight: Radius.circular(16.r),
                      ),
                    ),
                    padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 32.h),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                              ).createShader(bounds),
                              blendMode: BlendMode.srcIn,
                              child: Text(
                                _emotionTitle,
                                style: GoogleFonts.inter(
                                  fontSize: 40.sp,
                                  fontWeight: FontWeight.bold,
                                  height: 1.0,
                                  letterSpacing: 0,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Center(
                            child: Text(
                              'Feeling ${_emotionTitle}',
                              style: GoogleFonts.inter(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            _emotionDescription,
                            style: GoogleFonts.inter(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              height: 1.65,
                              letterSpacing: 0,
                            ),
                          ),
                          if (widget.emotionData?.text != null &&
                              widget.emotionData!.text!.isNotEmpty) ...[
                            SizedBox(height: 12.h),
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2A2A2A),
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Text(
                                '"${widget.emotionData!.text}"',
                                style: GoogleFonts.inter(
                                  fontSize: 14.sp,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ),
                          ],
                          SizedBox(height: 20.h),
                          Text(
                            'Not quite right? Choose how you feel:',
                            style: GoogleFonts.inter(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF696969),
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8.w,
                            runSpacing: 8.h,
                            children: EmotionLabel.values.map((e) {
                              final isSelected = _selectedEmotion == e;
                              return GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedEmotion = e),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                    vertical: 10.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(
                                            0xFFFF467E,
                                          ).withValues(alpha: 0.3)
                                        : const Color(0xFF2A2A2A),
                                    borderRadius: BorderRadius.circular(10.r),
                                    border: isSelected
                                        ? Border.all(
                                            color: const Color(0xFFFF467E),
                                            width: 1.5,
                                          )
                                        : null,
                                  ),
                                  child: Text(
                                    e.displayName,
                                    style: GoogleFonts.inter(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w500,
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.white.withValues(alpha: 0.8),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          SizedBox(height: 28.h),
                          Center(
                            child: Container(
                              width: 300.w,
                              height: 180.w,
                              decoration: BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFFFF467E,
                                    ).withValues(alpha: 0.5),
                                    blurRadius: 46.5.r,
                                    spreadRadius: 0,
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16.r),
                                child: Container(
                                  color: const Color(0xFF2A2A2A),
                                  alignment: Alignment.center,
                                  child: Text(
                                    _selectedEmotion.emoji,
                                    style: TextStyle(
                                      fontSize: 80.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 32.h),
                          GestureDetector(
                            onTap: _navigateToCreatePost,
                            child: Container(
                              width: double.infinity,
                              height: 48.h,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0xFFFF467E),
                                    Color(0xFFFF9557),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                              child: Center(
                                child: Text(
                                  'Create post',
                                  style: GoogleFonts.beVietnamPro(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                    letterSpacing: 0,
                                    height: 0.8,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Center(
                            child: GestureDetector(
                              onTap: () => context.push(AppRoutes.socialMoods),
                              child: Text(
                                'Just view my mood',
                                style: GoogleFonts.inter(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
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
