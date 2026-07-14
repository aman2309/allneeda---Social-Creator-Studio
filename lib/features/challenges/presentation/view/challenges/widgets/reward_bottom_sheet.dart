import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RewardBottomSheet {

  static Future<bool?> show(
      BuildContext context, {
        required TextEditingController titleController,
        required TextEditingController usageController,
        required VoidCallback onSave,
      }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xff0F0F0F),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(28.r),
                topRight: Radius.circular(28.r),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      SizedBox(height: 10.h),

                      Container(
                        width: 52.w,
                        height: 5.h,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                      ),

                      SizedBox(height: 22.h),

                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18.w),
                        child: Row(
                          children: [

                            Text(
                              "Reward",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            const Spacer(),

                            InkWell(
                              onTap: () => Navigator.pop(context),
                              child: Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 28.sp,
                              ),
                            )
                          ],
                        ),
                      ),

                      SizedBox(height: 18.h),

                      Divider(
                        color: Colors.white12,
                        height: 1,
                      ),

                      SizedBox(height: 26.h),

                      Text(
                        "Add challenge reward",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 20.sp,
                        ),
                      ),

                      SizedBox(height: 14.h),

                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            _title(),

                            SizedBox(height: 8.h),

                            _field(
                              controller: titleController,
                              hint: "e.g. \$100 gift card",
                            ),

                            SizedBox(height: 22.h),

                            _usage(),

                            SizedBox(height: 8.h),

                            _field(
                              controller: usageController,
                              hint:
                              "Write how to use this reward",
                              maxLines: 4,
                            ),

                            SizedBox(height: 30.h),

                            InkWell(
                              onTap: () {

                                if (titleController.text.trim().isEmpty) {
                                  return;
                                }

                                if (usageController.text.trim().isEmpty) {
                                  return;
                                }

                                onSave();

                                Navigator.pop(context,true);
                              },
                              child: Container(
                                height: 50.h,
                                decoration: BoxDecoration(
                                  borderRadius:
                                  BorderRadius.circular(18.r),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xff46B2FF),
                                      Color(0xff8D58FF),
                                      Color(0xffFF2D81),
                                    ],
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    "Add",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18.sp,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(height: 20.h),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static Widget _title() {
    return RichText(
      text: const TextSpan(
        children: [
          TextSpan(
            text: "Title",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextSpan(
            text: " *",
            style: TextStyle(color: Colors.red),
          ),
        ],
      ),
    );
  }

  static Widget _usage() {
    return RichText(
      text: const TextSpan(
        children: [
          TextSpan(
            text: "Usage",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextSpan(
            text: " *",
            style: TextStyle(color: Colors.red),
          ),
        ],
      ),
    );
  }

  static Widget _field({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: const Color(0xff151515),
        contentPadding: const EdgeInsets.all(18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide:
          const BorderSide(color: Color(0xff303030)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide:
          const BorderSide(color: Color(0xff303030)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide:
          const BorderSide(color: Colors.white24),
        ),
      ),
    );
  }
}