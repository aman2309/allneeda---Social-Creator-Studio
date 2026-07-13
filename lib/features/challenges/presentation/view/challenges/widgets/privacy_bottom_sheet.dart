import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum PostPrivacy {
  everyone,
  friends,
  onlyMe,
}

extension PostPrivacyApi on PostPrivacy {
  String get apiValue {
    switch (this) {
      case PostPrivacy.everyone:
        return "everyone";

      case PostPrivacy.friends:
        return "friends";

      case PostPrivacy.onlyMe:
        return "only_me";
    }
  }

  String get title {
    switch (this) {
      case PostPrivacy.everyone:
        return "Everyone";

      case PostPrivacy.friends:
        return "Friends";

      case PostPrivacy.onlyMe:
        return "Only you";
    }
  }

  String? get subtitle {
    switch (this) {
      case PostPrivacy.everyone:
        return null;

      case PostPrivacy.friends:
        return "Followers you follow back";

      case PostPrivacy.onlyMe:
        return null;
    }
  }

  IconData get icon {
    switch (this) {
      case PostPrivacy.everyone:
        return Icons.public;

      case PostPrivacy.friends:
        return Icons.people_outline;

      case PostPrivacy.onlyMe:
        return Icons.lock_outline;
    }
  }
}

class PrivacyBottomSheet {
  static Future<PostPrivacy?> show(
      BuildContext context, {
        required PostPrivacy initial,
      }) {
    PostPrivacy selected = initial;

    return showModalBottomSheet<PostPrivacy>(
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

                    SizedBox(height: 22.h),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 22.w),
                      child: Row(
                        children: [

                          Text(
                            "Privacy settings",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15.sp,
                            ),
                          ),

                          const Spacer(),

                          InkWell(
                            onTap: () =>
                                Navigator.pop(context, selected),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 18.h),

                    Divider(color: Colors.white12),

                    Padding(
                      padding: EdgeInsets.all(22.w),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Select who can see your post",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.sp,
                          ),
                        ),
                      ),
                    ),

                    ...PostPrivacy.values.map(
                          (e) => InkWell(
                        // onTap: () {
                        //   setState(() {
                        //     selected = e;
                        //   });
                        // },
                            onTap: () {
                              Navigator.pop(context, e);
                            },
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 22.w,
                            vertical: 12.h,
                          ),
                          child: Row(
                            children: [

                              Icon(
                                e.icon,
                                color: Colors.white,
                                size: 22.sp,
                              ),

                              SizedBox(width: 16.w),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [

                                    Text(
                                      e.title,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight:
                                        FontWeight.w600,
                                        fontSize: 15.sp,
                                      ),
                                    ),

                                    if (e.subtitle != null)
                                      Padding(
                                        padding:
                                        EdgeInsets.only(top: 4.h),
                                        child: Text(
                                          e.subtitle!,
                                          style: TextStyle(
                                            color: Colors.white54,
                                            fontSize: 12.sp,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              _RadioCircle(
                                selected: selected == e,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 30.h),

                    // Padding(
                    //   padding: EdgeInsets.symmetric(
                    //     horizontal: 22.w,
                    //   ),
                    //   child: SizedBox(
                    //     width: double.infinity,
                    //     height: 52.h,
                    //     child: ElevatedButton(
                    //       onPressed: () {
                    //         Navigator.pop(context, selected);
                    //       },
                    //       style: ElevatedButton.styleFrom(
                    //         backgroundColor:
                    //         const Color(0xffFF2D8D),
                    //         shape: RoundedRectangleBorder(
                    //           borderRadius:
                    //           BorderRadius.circular(16.r),
                    //         ),
                    //       ),
                    //       child: Text(
                    //         "Done",
                    //         style: TextStyle(
                    //           color: Colors.white,
                    //           fontWeight: FontWeight.w700,
                    //           fontSize: 16.sp,
                    //         ),
                    //       ),
                    //     ),
                    //   ),
                    // ),

                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _RadioCircle extends StatelessWidget {
  final bool selected;

  const _RadioCircle({
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    if (!selected) {
      return Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white24,
          ),
        ),
      );
    }

    return Container(
      width: 24,
      height: 24,
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            Color(0xff3AA0FF),
            Color(0xff8F49FF),
            Color(0xffFF2D8D),
          ],
        ),
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}