import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/search_result_item.dart';

class ResultTileVideo extends StatelessWidget {
  final VideoResult video;
  final VoidCallback onTap;

  const ResultTileVideo({super.key, required this.video, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          color: const Color(0xFF1A1A1A),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: video.coverImage.isNotEmpty
                    ? Image.network(
                        video.coverImage,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: Colors.grey.withValues(alpha: 0.1),
                          child: Icon(
                            Icons.broken_image,
                            color: Colors.white.withValues(alpha: 0.2),
                            size: 24.w,
                          ),
                        ),
                      )
                    : Container(
                        color: Colors.grey.withValues(alpha: 0.1),
                        child: Icon(
                          Icons.image,
                          color: Colors.white.withValues(alpha: 0.2),
                          size: 24.w,
                        ),
                      ),
              ),
              Center(
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 32.w,
                ),
              ),
              Positioned(
                left: 10.w,
                bottom: 10.h,
                child: Row(
                  children: [
                    Icon(
                      Icons.visibility_outlined,
                      color: Colors.white,
                      size: 14.w,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      _formatCount(video.viewCount),
                      style: GoogleFonts.sora(
                        color: Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              // Optionally add title overlay if needed, but "similar to profile" usually means minimal
            ],
          ),
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
    return count.toString();
  }
}
