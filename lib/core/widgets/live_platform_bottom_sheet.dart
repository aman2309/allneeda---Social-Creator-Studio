import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LivePlatformBottomSheet extends StatefulWidget {
  final Future<void> Function() onGoLive;

  const LivePlatformBottomSheet({
    super.key,
    required this.onGoLive,
  });

  static Future<void> show(
      BuildContext context, {
        required Future<void> Function() onGoLive,
      }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LivePlatformBottomSheet(
        onGoLive: onGoLive,
      ),
    );
  }

  @override
  State<LivePlatformBottomSheet> createState() =>
      _LivePlatformBottomSheetState();
}

class _LivePlatformBottomSheetState
    extends State<LivePlatformBottomSheet> {
  bool allneedaSelected = true;

  bool facebookSelected = false;
  bool instagramSelected = false;
  bool tiktokSelected = false;
  bool twitterSelected = false;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF050505),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(32.r),
            topRight: Radius.circular(32.r),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            top: 12.h,
            bottom: 20.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60.w,
                height: 5.h,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ),

              SizedBox(height: 24.h),

              Row(
                children: [
                  Text(
                    "Select platforms",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 28.sp,
                    ),
                  )
                ],
              ),

              SizedBox(height: 24.h),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      "You can post at a time on",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16.sp,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 18.h),

              _platformTile(
                title: "Allneeda",
                image: "assets/images/share/allneeda.png",
                selected: allneedaSelected,
                onTap: () {
                  setState(() {
                    allneedaSelected = !allneedaSelected;
                  });
                },
              ),

              _platformTile(
                title: "Facebook",
                image: "assets/images/share/facebook.png",
                selected: facebookSelected,
                onTap: () {
                  setState(() {
                    facebookSelected = !facebookSelected;
                  });
                },
              ),

              _platformTile(
                title: "Instagram",
                image: "assets/images/share/instagram.png",
                selected: instagramSelected,
                onTap: () {
                  setState(() {
                    instagramSelected = !instagramSelected;
                  });
                },
              ),

              _platformTile(
                title: "TikTok",
                image: "assets/images/share/tiktok.png",
                selected: tiktokSelected,
                onTap: () {
                  setState(() {
                    tiktokSelected = !tiktokSelected;
                  });
                },
              ),

              _platformTile(
                title: "Twitter",
                image: "assets/images/share/x.png",
                selected: twitterSelected,
                onTap: () {
                  setState(() {
                    twitterSelected = !twitterSelected;
                  });
                },
              ),

              SizedBox(height: 24.h),

              SizedBox(
                width: double.infinity,
                height: 58.h,
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);

                    await widget.onGoLive();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF2E79),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(32.r),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 8.w,
                        height: 8.w,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        "Go live",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _platformTile({
    required String title,
    required String image,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 18.h),
      child: Row(
        children: [
          Image.asset(
            image,
            width: 46.w,
            height: 46.w,
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Container(
              width: 28.w,
              height: 28.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6.r),
                color: selected
                    ? const Color(0xFFFF2E79)
                    : Colors.transparent,
                border: Border.all(
                  color: selected
                      ? const Color(0xFFFF2E79)
                      : Colors.white24,
                ),
              ),
              child: selected
                  ? Icon(
                Icons.check,
                color: Colors.white,
                size: 18.sp,
              )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}