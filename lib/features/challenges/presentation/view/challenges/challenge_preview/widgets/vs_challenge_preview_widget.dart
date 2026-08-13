import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../challenge_preview_model.dart';

class _PreviewImage extends StatelessWidget {
  final String image;
  final BoxFit fit;

  const _PreviewImage({
    required this.image,
  }) : fit = BoxFit.cover;

  @override
  Widget build(BuildContext context) {
    if (image.isEmpty) {
      return Container(
        color: Colors.grey.shade900,
      );
    }

    if (image.startsWith("http")) {
      return Image.network(
        image,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
      );
    }

    return Image.file(
      File(image),
      fit: fit,
      width: double.infinity,
      height: double.infinity,
    );
  }
}
class VsChallengePreviewWidget extends StatelessWidget {
  final ChallengePreviewModel model;

  const VsChallengePreviewWidget({
    super.key,
    required this.model,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [

        /// LEFT IMAGE
        Positioned.fill(
          child: ClipPath(
            clipper: _LeftClipper(),
            child: _PreviewImage(
              image: model.image1,
            ),
          ),
        ),

        /// RIGHT IMAGE
        Positioned.fill(
          child: ClipPath(
            clipper: _RightClipper(),
            child: _PreviewImage(
              image: model.image2,
            ),
          ),
        ),

        /// Dark Overlay
        Positioned.fill(
          child: Container(
            color: Colors.black.withValues(alpha: .18),
          ),
        ),

        /// Top Gradient
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 180.h,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black87,
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        /// Bottom Gradient
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 360.h,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black,
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        Positioned(
          top: MediaQuery.of(context).size.height * .33,
          left: 0,
          right: 0,
          child: Center(
            child: Image.asset(
              "assets/images/social/challenge/vs_challenge.webp",
              width: 90.w,
              height: 90.w,
              fit: BoxFit.contain,color: Colors.white,
            ),
          ),
        ),

        Positioned(
          left: 0.w,
          right: 70.w, // right action bar ke liye thodi space
          bottom: 355.h,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  model.title1,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                child: Text(
                  "VS",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Expanded(
                child: Text(
                  model.title2, // <-- title2 use karo
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 10.w,
          right: 80.w,
          bottom: 330.h,
          child: Text(
            model.caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: 15.sp,
              height: 1.4,
            ),
          ),
        ),
        Positioned(
          left: 10.w,
          right: 20.w,
          bottom: 145.h,
          child: _VsVoteSection(
            model: model,
          ),
        ),

      ],
    );
  }
}
class _LeftClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width * .64, 0);
    path.lineTo(size.width * .42, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return false;
  }
}
class _RightClipper extends CustomClipper<Path> {

  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(size.width * .64, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(size.width * .42, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) {

    return false;
  }
}
class _VsVoteSection extends StatelessWidget {
  const _VsVoteSection({
    required this.model,
  });

  final ChallengePreviewModel model;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [

        Align(
          alignment: Alignment.topLeft,
          child: Container(
            width: 80,
            height: 38.h,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: Colors.white24,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              "Vote",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        SizedBox(height: 18.h),


        _voteRow(
          image: model.image1,
          title: model.title1,
          percent: "50%",
          votes: "56 votes",
          progress: .50,
          progressColor: const Color(0xff34C759),
        ),

        SizedBox(height: 8.h),

        _voteRow(
          image: model.image2,
          title: model.title2,
          percent: "25%",
          votes: "23 votes",
          progress: .25,
          progressColor: const Color(0xffFF3B30),
        ),

      ],
    );
  }
  Widget _voteRow({
    required String image,
    required String title,
    required String percent,
    required String votes,
    required double progress,
    required Color progressColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // ClipOval(
        //   child: image.startsWith("http")
        //       ? Image.network(
        //     image,
        //     width: 35.w,
        //     height: 35.w,
        //     fit: BoxFit.cover,
        //   )
        //       : Image.file(
        //     File(image),
        //     width: 35.w,
        //     height: 35.w,
        //     fit: BoxFit.cover,
        //   ),
        // ),
        ClipOval(
          child: image.isEmpty
              ? Container(
            width: 35.w,
            height: 35.w,
            color: Colors.grey.shade700,
            child: Icon(
              Icons.image,
              color: Colors.white70,
              size: 18.sp,
            ),
          )
              : image.startsWith("http")
              ? Image.network(
            image,
            width: 35.w,
            height: 35.w,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: 35.w,
              height: 35.w,
              color: Colors.grey.shade700,
              child: Icon(
                Icons.broken_image,
                color: Colors.white70,
                size: 18.sp,
              ),
            ),
          )
              : Image.file(
            File(image),
            width: 35.w,
            height: 35.w,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: 35.w,
              height: 35.w,
              color: Colors.grey.shade700,
              child: Icon(
                Icons.broken_image,
                color: Colors.white70,
                size: 18.sp,
              ),
            ),
          ),
        ),

        SizedBox(width: 12.w),

        SizedBox(
          width: 245.w, // <-- adjust 270-290 if needed
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// Title + %
              Row(
                children: [

                  SizedBox(
                    width: 150.w,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: 60.w,),

                  Text(
                    percent,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13.sp,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 6.h),

              /// Progress + Votes
              Row(
                children: [

                  SizedBox(
                    width: 170.w,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20.r),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 5.h,
                        backgroundColor: Colors.white24,
                        valueColor: AlwaysStoppedAnimation(progressColor),
                      ),
                    ),
                  ),

                  SizedBox(width: 10.w),

                  SizedBox(
                    child: Text(
                      votes,
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }}