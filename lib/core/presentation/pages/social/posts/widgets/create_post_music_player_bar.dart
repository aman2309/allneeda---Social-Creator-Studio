import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

class CreatePostMusicPlayerBar extends StatefulWidget {
  const CreatePostMusicPlayerBar({
    super.key,
    required this.trackTitle,
    this.songImage,
    this.onClose,
    this.isPlaying = false,
    this.rotationDuration = const Duration(seconds: 12),
  });

  final String trackTitle;
  final String? songImage;
  final VoidCallback? onClose;

  /// When true, the song artwork will rotate slowly.
  final bool isPlaying;

  /// Duration for a full rotation when [isPlaying] is true.
  final Duration rotationDuration;

  @override
  State<CreatePostMusicPlayerBar> createState() =>
      _CreatePostMusicPlayerBarState();
}

class _CreatePostMusicPlayerBarState extends State<CreatePostMusicPlayerBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: widget.rotationDuration,
    );
    if (widget.isPlaying) {
      _rotationController.repeat();
    }
  }

  @override
  void didUpdateWidget(CreatePostMusicPlayerBar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.rotationDuration != oldWidget.rotationDuration) {
      _rotationController.duration = widget.rotationDuration;
    }

    if (widget.isPlaying && !_rotationController.isAnimating) {
      _rotationController.repeat();
    } else if (!widget.isPlaying && _rotationController.isAnimating) {
      _rotationController.stop();
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 347.w,
      height: 41.h,
      padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: const Color(0xFF484848),
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Row(
        children: [
          // Music image or icon
          if (widget.songImage != null && widget.songImage!.isNotEmpty)
            RotationTransition(
              turns: _rotationController,
              child: ClipOval(
                child: Image.network(
                  widget.songImage!,
                  width: 35.r,
                  height: 35.r,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      SvgPicture.asset(
                        'assets/icons/social/music_note.svg',
                        width: 20.w,
                        height: 21.h,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return SizedBox(
                      width: 35.r,
                      height: 35.r,
                      child: const Center(
                        child: const ThemedLoader(
                          useLightColor: true,
                          strokeWidth: 2,
                        ),
                      ),
                    );
                  },
                ),
              ),
            )
          else
            SvgPicture.asset(
              'assets/icons/social/music_note.svg',
              width: 20.w,
              height: 21.h,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
              errorBuilder: (context, error, stackTrace) =>
                  Icon(Icons.music_note, color: Colors.white, size: 20.w),
            ),
          SizedBox(width: 7.w),
          // Track title
          Expanded(
            child: Text(
              widget.trackTitle,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                letterSpacing: 0.2,
                height: 1.4,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Close button (only show if onClose callback is provided)
          if (widget.onClose != null)
            GestureDetector(
              onTap: widget.onClose,
              child: SvgPicture.asset(
                'assets/icons/social/add_image_close.svg',
                width: 18.w,
                height: 19.h,
                colorFilter: const ColorFilter.mode(
                  Colors.grey,
                  BlendMode.srcIn,
                ),
                errorBuilder: (context, error, stackTrace) =>
                    Icon(Icons.close, color: Colors.white, size: 18.w),
              ),
            ),
        ],
      ),
    );
  }
}
