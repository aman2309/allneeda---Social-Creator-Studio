import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PostMoreOptions {
  final bool allowComments;
  final bool allowReuse;
  final bool aiGeneratedContent;
  final bool saveToDevice;
  final bool saveWithWatermark;

  const PostMoreOptions({
    this.allowComments = true,
    this.allowReuse = true,
    this.aiGeneratedContent = false,
    this.saveToDevice = false,
    this.saveWithWatermark = false,
  });

  PostMoreOptions copyWith({
    bool? allowComments,
    bool? allowReuse,
    bool? aiGeneratedContent,
    bool? saveToDevice,
    bool? saveWithWatermark,
  }) {
    return PostMoreOptions(
      allowComments: allowComments ?? this.allowComments,
      allowReuse: allowReuse ?? this.allowReuse,
      aiGeneratedContent:
      aiGeneratedContent ?? this.aiGeneratedContent,
      saveToDevice: saveToDevice ?? this.saveToDevice,
      saveWithWatermark:
      saveWithWatermark ?? this.saveWithWatermark,
    );
  }
}

class MoreOptionsBottomSheet {
  static Future<PostMoreOptions?> show(
      BuildContext context, {
        required PostMoreOptions initial,
      }) {
    PostMoreOptions value = initial;

    return showModalBottomSheet<PostMoreOptions>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setState) {
            return SafeArea(
              top: false,
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xff111111),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    SizedBox(height: 12.h),

                    Container(
                      width: 56.w,
                      height: 5.h,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),

                    SizedBox(height: 20.h),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 22.w),
                      child: Row(
                        children: [

                          Text(
                            "More options",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),

                          const Spacer(),

                          InkWell(
                            onTap: () => Navigator.pop(context, value),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 18.h),

                    Divider(
                      color: Colors.white12,
                      height: 1,
                    ),


                    _tile(
                      icon: Icons.mode_comment_outlined,
                      title: "Allow comments",
                      value: value.allowComments,
                      onChanged: (v) {
                        setState(() {
                          value = value.copyWith(
                            allowComments: v,
                          );
                        });
                      },
                    ),

                    _tile(
                      icon: Icons.recycling_outlined,
                      title: "Allow reuse of content",
                      subtitle:
                      "Remake, add to story, stickers.",
                      value: value.allowReuse,
                      onChanged: (v) {
                        setState(() {
                          value = value.copyWith(
                            allowReuse: v,
                          );
                        });
                      },
                    ),

                    SizedBox(height: 8.h),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 22.w),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Advanced settings",
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 10.h),

                    _tile(
                      icon: Icons.auto_awesome_outlined,
                      title: "Ai generated content",
                      subtitle:
                      "Add this label to tell your viewers that this content is generated or edited with Ai",
                      value: value.aiGeneratedContent,
                      onChanged: (v) {
                        setState(() {
                          value = value.copyWith(
                            aiGeneratedContent: v,
                          );
                        });
                      },
                    ),

                    _tile(
                      icon: Icons.download_outlined,
                      title: "Save to device",
                      subtitle:
                      "Your post will be saved to devices unless a violation is found.",
                      value: value.saveToDevice,
                      onChanged: (v) {
                        setState(() {
                          value = value.copyWith(
                            saveToDevice: v,
                          );
                        });
                      },
                    ),

                    _tile(
                      icon: Icons.crop_square_outlined,
                      title: "Save posts with watermark",
                      subtitle:
                      "This only affects photos or videos posted by you.",
                      value: value.saveWithWatermark,
                      onChanged: (v) {
                        setState(() {
                          value = value.copyWith(
                            saveWithWatermark: v,
                          );
                        });
                      },
                    ),

                    SizedBox(height: 28.h),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static Widget _tile({
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(
       horizontal: 12,vertical: 8
      ),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: const Color(0xff191919),
          borderRadius: BorderRadius.circular(22.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Icon(
              icon,
              color: Colors.white,
              size: 18.sp,
            ),

            SizedBox(width: 16.w),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [

                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14.sp,
                    ),
                  ),

                  if (subtitle != null) ...[
                    SizedBox(height: 6.h),

                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11.sp,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            SizedBox(width: 12.w),

            Transform.scale(
              scale: .95,
              child: Switch(
                value: value,
                onChanged: onChanged,
                activeColor: Colors.white,
                activeTrackColor: const Color(0xff2ED158),
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: const Color(0xff2E2E2E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}