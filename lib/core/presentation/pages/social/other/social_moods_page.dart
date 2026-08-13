import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';

/// Page showing moods - your mood and friends' moods
class SocialMoodsPage extends StatelessWidget {
  const SocialMoodsPage({super.key});

  static const String _emojiImagePath =
      'assets/images/social/mood_emoji_small.webp';
  static const String _friendAvatar1Path =
      'assets/images/social/friend_avatar_stephen.webp';
  static const String _friendAvatar2Path =
      'assets/images/social/friend_avatar_erin.webp';
  static const String _friendAvatar3Path =
      'assets/images/social/friend_avatar_daisy.webp';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button and title
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0.h, 20.w, 0),
              child: Row(
                children: [
                  // Back button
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
                  // Title
                  Text(
                    'Moods',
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
            SizedBox(height: 20.h),
            // Your mood card
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(14.r),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF467E).withValues(alpha: 0.25),
                      blurRadius: 4.r,
                      offset: Offset(0, 4.h),
                    ),
                  ],
                ),
                padding: EdgeInsets.fromLTRB(18.w, 19.h, 18.w, 16.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // "Your mood is live now 🌈" text
                    Text(
                      'Your mood is live now 🌈',
                      style: GoogleFonts.inter(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF696969),
                        letterSpacing: 0,
                        height: 1.0,
                      ),
                    ),
                    SizedBox(height: 18.h),
                    // Emoji and text row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Emoji image
                        Container(
                          width: 120.w,
                          height: 120.w,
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
                            borderRadius: BorderRadius.circular(1000.r),
                            child: Image.asset(
                              _emojiImagePath,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    color: const Color(0xFF2A2A2A),
                                    child: Icon(
                                      Icons.sentiment_very_satisfied,
                                      size: 60.w,
                                      color: Colors.yellow,
                                    ),
                                  ),
                            ),
                          ),
                        ),
                        SizedBox(width: 16.w),
                        // Title and description
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Gradient title "Joyful"
                              ShaderMask(
                                shaderCallback: (bounds) =>
                                    const LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        Color(0xFFFF467E),
                                        Color(0xFFFF9557),
                                      ],
                                    ).createShader(bounds),
                                blendMode: BlendMode.srcIn,
                                child: Text(
                                  'Joyful',
                                  style: GoogleFonts.inter(
                                    fontSize: 24.sp,
                                    fontWeight: FontWeight.bold,
                                    height: 1.67,
                                    letterSpacing: 0,
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              // Description text
                              Text(
                                'Your words and tone suggest excitement and happiness. You seem motivated and ready for the day',
                                style: GoogleFonts.inter(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                  height: 1.29,
                                  letterSpacing: 0,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    // Intensity and time row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Intensity
                        Text(
                          'Intensity: High',
                          style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            letterSpacing: 0,
                            height: 1.14,
                          ),
                        ),
                        // Time
                        Text(
                          '5 sec ago',
                          style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF696969),
                            letterSpacing: 0,
                            height: 1.14,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    // Buttons row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Go to Profile button
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              context.go(
                                '${AppRoutes.socialNavigation}?index=4',
                              );
                            },
                            child: Container(
                              height: 34.h,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.w,
                                ),
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Center(
                                child: Text(
                                  'Go to Profile',
                                  style: GoogleFonts.inter(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                    letterSpacing: 0,
                                    height: 1.33,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 29.w),
                        // View AR Visual button
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              _showArVisualDialog(context);
                            },
                            child: Container(
                              height: 34.h,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Center(
                                child: Text(
                                  'View AR Visual',
                                  style: GoogleFonts.inter(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                    letterSpacing: 0,
                                    height: 1.33,
                                  ),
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
            ),
            SizedBox(height: 40.h),
            // Friends Mood section
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Friends Mood title
                    Text(
                      'Friends Mood',
                      style: GoogleFonts.inter(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF696969),
                        letterSpacing: 0,
                        height: 1.0,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    // Friend mood items
                    _FriendMoodItem(
                      avatarPath: _friendAvatar1Path,
                      name: 'Stephen Yustiono',
                      emoji: '😔',
                      mood: 'Sad',
                      intensity: 'High',
                      time: '9:40 AM',
                      emojiImagePath: 'assets/images/social/sad_emoji.webp',
                      description:
                          'Your words and tone suggest excitement and happiness. You seem motivated and ready for the day',
                      isHighlighted: false,
                    ),
                    SizedBox(height: 12.h),
                    _FriendMoodItem(
                      avatarPath: _friendAvatar2Path,
                      name: 'Erin Steed',
                      emoji: '😟',
                      mood: 'Stressed',
                      intensity: 'High',
                      time: '9:40 AM',
                      emojiImagePath: 'assets/images/social/sad_emoji.webp',
                      description:
                          'Your words and tone suggest excitement and happiness. You seem motivated and ready for the day',
                      isHighlighted: false,
                    ),
                    SizedBox(height: 12.h),
                    _FriendMoodItem(
                      avatarPath: _friendAvatar3Path,
                      name: 'Daisy Tinsley',
                      emoji: '😌',
                      mood: 'Calm',
                      intensity: 'High',
                      time: '9:40 AM',
                      emojiImagePath:
                          'assets/images/social/ar_visual_emoji.webp',
                      description:
                          'Your words and tone suggest excitement and happiness. You seem motivated and ready for the day',
                      isHighlighted: true,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showArVisualDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (context) => const _MoodVisualDialog(
        moodName: 'Joyful',
        emojiImagePath: 'assets/images/social/ar_visual_emoji.webp',
        description:
            'Your words and tone suggest excitement and happiness. You seem motivated and ready for the day',
      ),
    );
  }
}

/// Mood Visual Dialog Widget (reusable for AR Visual and Friend Moods)
class _MoodVisualDialog extends StatelessWidget {
  const _MoodVisualDialog({
    required this.moodName,
    required this.emojiImagePath,
    required this.description,
  });

  final String moodName;
  final String emojiImagePath;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0E0E0E),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFFF467E), width: 3.w),
        ),
        child: Stack(
          children: [
            // Content with padding
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Emoji image with shadow
                  Container(
                    width: 309.w,
                    height: 309.w,
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF467E).withValues(alpha: 0.5),
                          blurRadius: 46.5.r,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(1000.r),
                      child: Image.asset(
                        emojiImagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: const Color(0xFF2A2A2A),
                          child: Icon(
                            Icons.sentiment_very_satisfied,
                            size: 100.w,
                            color: Colors.yellow,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  // Gradient title
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                    ).createShader(bounds),
                    blendMode: BlendMode.srcIn,
                    child: Text(
                      moodName,
                      style: GoogleFonts.inter(
                        fontSize: 40.sp,
                        fontWeight: FontWeight.bold,
                        height: 1.0,
                        letterSpacing: 0,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  // Description text
                  Text(
                    description,
                    style: GoogleFonts.inter(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      height: 1.65,
                      letterSpacing: 0,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            // Close button - absolutely positioned
            Positioned(
              top: 16.h,
              right: 16.w,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFF525252),
                    borderRadius: BorderRadius.circular(1000.r),
                  ),
                  child: Icon(Icons.close, color: Colors.white, size: 24.w),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Friend mood item widget
class _FriendMoodItem extends StatelessWidget {
  const _FriendMoodItem({
    required this.avatarPath,
    required this.name,
    required this.emoji,
    required this.mood,
    required this.intensity,
    required this.time,
    required this.emojiImagePath,
    required this.description,
    this.isHighlighted = false,
  });

  final String avatarPath;
  final String name;
  final String emoji;
  final String mood;
  final String intensity;
  final String time;
  final String emojiImagePath;
  final String description;
  final bool isHighlighted;

  void _showMoodDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (context) => _MoodVisualDialog(
        moodName: mood,
        emojiImagePath: emojiImagePath,
        description: description,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showMoodDialog(context),
      child: Container(
        padding: EdgeInsets.fromLTRB(5.w, 4.h, 5.w, 4.h),
        decoration: BoxDecoration(
          color: isHighlighted
              ? const Color(0xFF3B3B3B)
              : const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 45.346.w,
              height: 45.346.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(1000.r),
                child: Image.asset(
                  avatarPath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: const Color(0xFF2A2A2A),
                    child: Icon(Icons.person, size: 30.w, color: Colors.white),
                  ),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            // Name and mood info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Name
                  Text(
                    name,
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: 0,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  // Emoji and mood
                  Row(
                    children: [
                      Text(emoji, style: TextStyle(fontSize: 18.sp)),
                      SizedBox(width: 4.w),
                      Flexible(
                        child: Text(
                          '$mood, Intensity: $intensity',
                          style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                            color: Colors.white.withValues(alpha: 0.6),
                            letterSpacing: 0,
                            height: 1.2,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  // Time
                  Text(
                    time,
                    style: GoogleFonts.inter(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withValues(alpha: 0.6),
                      letterSpacing: 0,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
