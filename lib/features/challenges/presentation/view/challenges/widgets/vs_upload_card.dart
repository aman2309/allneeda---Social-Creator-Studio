import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class VsUploadCard extends StatelessWidget {
  const VsUploadCard({
    super.key,
    required this.title,
    required this.image,
    required this.isUploading,
    required this.onTap,
    required this.onRemove,
    this.imageUrl,
  });

  final String title;

  final File? image;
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
        height: 180.h,
        child: Stack(
          children: [
            DottedBorder(
              options: RoundedRectDottedBorderOptions(
                color: const Color(0xff707070),
                strokeWidth: 1.1,
                dashPattern: const [5, 5],
                radius: const Radius.circular(18),
                padding: EdgeInsets.zero,
              ),

              child: Container(
                width: double.infinity,
                height: 180.h,
                decoration: BoxDecoration(
                  color: const Color(0xff121212),
                  borderRadius: BorderRadius.circular(18.r),
                ),
                // child: image == null ? _placeholder() : _preview(),
                child: image != null
                    ? _buildFilePreview()
                    : (imageUrl != null && imageUrl!.isNotEmpty)
                    ? _buildNetworkPreview()
                    : _placeholder(),
              ),
            ),

            // if (image != null)
            if (image != null ||
                (imageUrl != null && imageUrl!.isNotEmpty))
              Positioned(
                right: 12,
                top: 12,
                child: InkWell(
                  onTap: onRemove,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: const BoxDecoration(
                      color: Colors.black87,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

            if (isUploading)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black54,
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

  Widget _placeholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.add_photo_alternate_outlined,
          size: 42,
          color: Colors.white,
        ),

        SizedBox(height: 14.h),

        Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildFilePreview() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18.r),
      child: Image.file(
        image!,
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
        loadingBuilder: (_, child, loading) {
          if (loading == null) return child;

          return const Center(
            child: CircularProgressIndicator(),
          );
        },
        errorBuilder: (_, __, ___) {
          return _placeholder();
        },
      ),
    );
  }
}
