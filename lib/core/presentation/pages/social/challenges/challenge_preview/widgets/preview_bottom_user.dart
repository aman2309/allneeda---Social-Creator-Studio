import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PreviewBottomUser extends StatelessWidget {
  final String profileImage;
  final String username;
  final String musicName;
  final String caption;
  final String? hasTag;

  const PreviewBottomUser({
    super.key,
    required this.profileImage,
    required this.username,
    required this.musicName,
    required this.caption,
    this.hasTag
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 18.w,
      right: 74.w, // space for right action bar
      bottom: 24.h,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [

          /// User Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              Container(
                width: 46.w,
                height: 46.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 1.2,
                  ),
                ),
                child: ClipOval(
                  child: profileImage.isEmpty
                      ? Container(
                    color: Colors.white24,
                    child: Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 22.sp,
                    ),
                  )
                      : Image.network(
                    profileImage,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              SizedBox(width: 12.w),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),

                    SizedBox(height: 5.h),

                    Row(
                      children: [

                        Icon(
                          Icons.music_note,
                          color: Colors.white70,
                          size: 15.sp,
                        ),

                        SizedBox(width: 4.w),

                        Expanded(
                          child: Text(
                            musicName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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

              SizedBox(width: 10.w),

              Container(
                height: 34.h,
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: Colors.white,
                    width: 1,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  "Follow",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.sp,
                  ),
                ),
              ),

            ],
          ),

          SizedBox(height: 14.h),

          Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: Text(
              caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: 15.sp,
                height: 1.45,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: Text(
              "#${hasTag}"??"",
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: 15.sp,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}