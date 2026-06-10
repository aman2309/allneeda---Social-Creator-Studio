import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

// Conditional: use real ML Kit on mobile (dart.library.io), stub elsewhere (e.g. web or when package not resolved).
import 'emotion_face_detection_stub.dart'
    if (dart.library.io) 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart'
    as face_detection;
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/models/social_create_models.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Page for sharing emotions via Text or Face (ML Kit).
class SocialEmotionsPage extends StatefulWidget {
  const SocialEmotionsPage({super.key});

  @override
  State<SocialEmotionsPage> createState() => _SocialEmotionsPageState();
}

class _SocialEmotionsPageState extends State<SocialEmotionsPage> {
  int _selectedInputMethod = 0; // 0: Text, 1: Face
  bool _showCameraInput = false;
  bool _cameraOpened = false;
  String? _capturedImagePath;
  EmotionLabel? _detectedFaceEmotion;
  bool _isAnalyzing = false;

  final TextEditingController _textController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  static const String _textIconPath = 'assets/icons/social/text_icon.svg';
  static const String _faceIconPath = 'assets/icons/social/face_icon.svg';

  @override
  void initState() {
    super.initState();
    _textController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    super.dispose();
  }

  /// Map ML Kit smilingProbability to emotion (happy / sad / neutral / mixed).
  EmotionLabel _smileToEmotion(double? smilingProbability) {
    if (smilingProbability == null) return EmotionLabel.neutral;
    if (smilingProbability >= 0.6) return EmotionLabel.happy;
    if (smilingProbability <= 0.25) return EmotionLabel.sad;
    return EmotionLabel.neutral;
  }

  /// Capture photo from front camera and run face detection.
  Future<void> _captureAndDetectFace() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        preferredCameraDevice: CameraDevice.front,
      );
      if (photo == null || !mounted) return;

      setState(() {
        _capturedImagePath = photo.path;
        _cameraOpened = true;
        _isAnalyzing = true;
      });

      final inputImage = face_detection.InputImage.fromFilePath(photo.path);
      final options = face_detection.FaceDetectorOptions(
        enableClassification: true,
        minFaceSize: 0.15,
        performanceMode: face_detection.FaceDetectorMode.fast,
      );
      final faceDetector = face_detection.FaceDetector(options: options);

      try {
        final faces = await faceDetector.processImage(inputImage);
        await faceDetector.close();

        if (!mounted) return;
        double? smileProb;
        if (faces.isNotEmpty) {
          smileProb = faces.first.smilingProbability;
        }
        setState(() {
          _detectedFaceEmotion = _smileToEmotion(smileProb);
          _isAnalyzing = false;
        });
      } catch (e) {
        await faceDetector.close();
        if (mounted) {
          setState(() {
            _detectedFaceEmotion = EmotionLabel.neutral;
            _isAnalyzing = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isAnalyzing = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Camera failed: $e')));
      }
    }
  }

  EmotionData _detectEmotionFromText(String text) {
    if (text.trim().isEmpty) {
      return const EmotionData(
        emotion: EmotionLabel.mixed,
        confidence: 0,
        source: 'text',
        text: null,
      );
    }
    final lower = text.toLowerCase();
    const happyWords = [
      'happy',
      'excited',
      'joy',
      'great',
      'good',
      'love',
      'amazing',
      'wonderful',
      'fantastic',
      'cheerful',
      'glad',
      'hopeful',
      'calm',
    ];
    const sadWords = [
      'sad',
      'tired',
      'down',
      'low',
      'bad',
      'upset',
      'angry',
      'anxious',
      'stressed',
      'worried',
      'lonely',
      'frustrated',
      'exhausted',
    ];
    int happyCount = 0, sadCount = 0;
    for (final w in happyWords) {
      if (lower.contains(w)) happyCount++;
    }
    for (final w in sadWords) {
      if (lower.contains(w)) sadCount++;
    }

    if (happyCount > sadCount) {
      return EmotionData(
        emotion: EmotionLabel.happy,
        confidence: 0.7 + (happyCount * 0.05).clamp(0.0, 0.2),
        source: 'text',
        text: text.trim(),
      );
    }
    if (sadCount > happyCount) {
      return EmotionData(
        emotion: EmotionLabel.sad,
        confidence: 0.7 + (sadCount * 0.05).clamp(0.0, 0.2),
        source: 'text',
        text: text.trim(),
      );
    }
    if (happyCount == 0 && sadCount == 0) {
      return EmotionData(
        emotion: EmotionLabel.neutral,
        confidence: 0.5,
        source: 'text',
        text: text.trim(),
      );
    }
    return EmotionData(
      emotion: EmotionLabel.mixed,
      confidence: 0.6,
      source: 'text',
      text: text.trim(),
    );
  }

  Widget _buildTextInputCard() {
    return Container(
      height: 196.h,
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(14.r),
      ),
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 14.h),
      child: TextField(
        controller: _textController,
        style: GoogleFonts.inter(
          fontSize: 16.sp,
          fontWeight: FontWeight.w400,
          color: Colors.white,
          letterSpacing: 0,
          height: 1.5,
        ),
        maxLines: null,
        expands: true,
        decoration: InputDecoration(
          hintText: "How are you feeling? e.g. I'm excited for today…",
          hintStyle: GoogleFonts.inter(
            fontSize: 16.sp,
            fontWeight: FontWeight.w400,
            color: Colors.white.withValues(alpha: 0.5),
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildFaceInputCard() {
    return Container(
      height: 220.h,
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(14.r),
      ),
      padding: EdgeInsets.all(16.w),
      child: _cameraOpened && _capturedImagePath != null
          ? Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: _isAnalyzing
                        ? const Center(
                            child: ThemedLoader(),
                          )
                        : Image.file(
                            File(_capturedImagePath!),
                            fit: BoxFit.contain,
                            width: double.infinity,
                          ),
                  ),
                ),
                if (_detectedFaceEmotion != null && !_isAnalyzing) ...[
                  SizedBox(height: 8.h),
                  Text(
                    'Detected: ${_detectedFaceEmotion!.displayName}',
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFFF467E),
                    ),
                  ),
                ],
                SizedBox(height: 8.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: () => setState(() {
                        _cameraOpened = false;
                        _capturedImagePath = null;
                        _detectedFaceEmotion = null;
                      }),
                      icon: const Icon(
                        Icons.refresh,
                        color: Colors.white70,
                        size: 20,
                      ),
                      label: Text(
                        'Retake',
                        style: GoogleFonts.inter(
                          color: Colors.white70,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            )
          : Center(
              child: GestureDetector(
                onTap: _isAnalyzing ? null : _captureAndDetectFace,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 16.h,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFFE2E2E2),
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.face_retouching_natural,
                        size: 48.w,
                        color: Colors.white70,
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        'Open camera to capture your face',
                        style: GoogleFonts.inter(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (_isAnalyzing) ...[
                        SizedBox(height: 12.h),
                        SizedBox(
                          width: 24.w,
                          height: 24.w,
                          child: const ThemedLoader(strokeWidth: 2),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasText = _textController.text.trim().isNotEmpty;
    final canGoNext =
        hasText || (_cameraOpened && _detectedFaceEmotion != null);
    final nextDisabled = _showCameraInput && (!_cameraOpened || _isAnalyzing);

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 12.h),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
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
                  SizedBox(width: 20.w),
                  Text(
                    'Share Emotions',
                    style: GoogleFonts.roboto(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How are you feeling right now?',
                      style: GoogleFonts.inter(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Share your mood through your expression or your words',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white70,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 20.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _InputMethodButton(
                          iconPath: _textIconPath,
                          label: 'Text',
                          isSelected: _selectedInputMethod == 0,
                          onTap: () => setState(() {
                            _selectedInputMethod = 0;
                            _showCameraInput = false;
                          }),
                        ),
                        SizedBox(width: 17.w),
                        _InputMethodButton(
                          iconPath: _faceIconPath,
                          label: 'Face',
                          isSelected: _selectedInputMethod == 1,
                          onTap: () => setState(() {
                            _selectedInputMethod = 1;
                            _showCameraInput = true;
                          }),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),
                    if (_showCameraInput)
                      _buildFaceInputCard()
                    else
                      _buildTextInputCard(),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
              child: GestureDetector(
                onTap: nextDisabled
                    ? null
                    : () {
                        if (!canGoNext) return;
                        EmotionData emotionData;
                        if (hasText) {
                          emotionData = _detectEmotionFromText(
                            _textController.text.trim(),
                          );
                        } else {
                          emotionData = EmotionData(
                            emotion: _detectedFaceEmotion!,
                            confidence: 0.8,
                            source: 'face',
                            text: null,
                          );
                        }
                        context.push(
                          AppRoutes.socialEmotionResult,
                          extra: <String, dynamic>{
                            'emotionData': emotionData,
                            if (_capturedImagePath != null)
                              'capturedImagePath': _capturedImagePath,
                          },
                        );
                      },
                child: Container(
                  width: double.infinity,
                  height: 48.h,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        const Color(0xFFFF467E),
                        const Color(0xFFFF9557),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Center(
                    child: Text(
                      'Next',
                      style: GoogleFonts.beVietnamPro(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w600,
                        color: nextDisabled
                            ? Colors.white.withValues(alpha: 0.54)
                            : Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InputMethodButton extends StatelessWidget {
  const _InputMethodButton({
    required this.iconPath,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String iconPath;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 88.w,
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(7.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              iconPath,
              width: 16.w,
              height: 16.w,
              colorFilter: ColorFilter.mode(
                isSelected ? Colors.black : Colors.white,
                BlendMode.srcIn,
              ),
            ),
            SizedBox(width: 8.w),
            Flexible(
              child: Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.black : Colors.white,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
