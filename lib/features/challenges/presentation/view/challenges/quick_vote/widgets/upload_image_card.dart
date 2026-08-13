import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class UploadImageCard extends StatelessWidget {
  const UploadImageCard({
    super.key,
    required this.imageFile,
    required this.isUploading,
    required this.onTap,
    required this.onRemove,
    this.imageUrl,
  });

  final File? imageFile;
  final String? imageUrl;
  final bool isUploading;

  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isUploading ? null : onTap,
      child: SizedBox(
        width: double.infinity,
        height: 170.h,
        child: Stack(
          children: [
            DottedBorder(
              options: RoundedRectDottedBorderOptions(
                color: const Color(0xff5A5A5A),
                strokeWidth: 1.2,
                dashPattern: const [5, 5],
                radius: Radius.circular(16),
                padding: EdgeInsets.all(16),
                // borderType: BorderType.RRect,
                // radius: Radius.circular(18.r),
              ),

              child: Container(
                width: double.infinity,
                height: 170.h,
                decoration: BoxDecoration(
                  color: const Color(0xff121212),
                  borderRadius: BorderRadius.circular(18.r),
                ),
                // child: imageFile == null
                //     ? _buildPlaceholder()
                //     : _buildPreview(),
                child: imageFile != null
                    ? _buildFilePreview()
                    : (imageUrl != null && imageUrl!.isNotEmpty)
                    ? _buildNetworkPreview()
                    : _buildPlaceholder(),
              ),
            ),

            // if (imageFile != null)
            if (imageFile != null ||
                (imageUrl != null && imageUrl!.isNotEmpty))
              Positioned(
                top: 10,
                right: 10,
                child: InkWell(
                  onTap: onRemove,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: Colors.black87,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),

            if (isUploading)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .55),
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                  child: const Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.add_photo_alternate_outlined,
          color: Colors.white,
          size: 38,
        ),
        SizedBox(height: 12.h),
        Text(
          "Upload an image",
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
  Widget _buildFilePreview() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18.r),
      child: Image.file(
        imageFile!,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }
  Widget _buildNetworkPreview() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18.r),
      child: Image.network(
        imageUrl!,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (_, child, progress) {
          if (progress == null) return child;

          return const Center(
            child: CircularProgressIndicator(),
          );
        },
        errorBuilder: (_, __, ___) {
          return _buildPlaceholder();
        },
      ),
    );
  }

}
