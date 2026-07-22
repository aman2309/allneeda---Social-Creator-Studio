import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TextReplyBottomSheet extends StatefulWidget {
  const TextReplyBottomSheet({
    super.key,
    required this.onSubmit,
  });

  final Future<void> Function(String text) onSubmit;

  @override
  State<TextReplyBottomSheet> createState() =>
      _TextReplyBottomSheetState();
}

class _TextReplyBottomSheetState
    extends State<TextReplyBottomSheet> {

  final TextEditingController controller =
  TextEditingController();

  bool isSubmitting = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {

    if (controller.text.trim().isEmpty) {
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    await widget.onSubmit(
      controller.text.trim(),
    );

    if (!mounted) return;

    Navigator.pop(context);

    setState(() {
      isSubmitting = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom:
          MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(30),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                Container(
                  width: 52.w,
                  height: 5.h,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade700,
                    borderRadius:
                    BorderRadius.circular(20),
                  ),
                ),

                SizedBox(height: 22.h),

                Row(
                  children: [

                    Text(
                      "Text reply",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const Spacer(),

                    InkWell(
                      onTap: (){
                        Navigator.pop(context);
                      },
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                      ),
                    )
                  ],
                ),

                SizedBox(height: 20.h),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Your reply",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                SizedBox(height: 12.h),

                TextField(
                  controller: controller,
                  maxLines: 6,
                  minLines: 6,

                  style: const TextStyle(
                    color: Colors.white,
                  ),

                  decoration: InputDecoration(
                    hintText:
                    "Write your reply here...",
                    hintStyle: const TextStyle(
                      color: Colors.white38,
                    ),

                    filled: true,

                    fillColor:
                    const Color(0xff0F0F0F),

                    contentPadding:
                    EdgeInsets.all(18.w),

                    border:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(18),
                      borderSide:
                      BorderSide(
                        color:
                        Colors.white10,
                      ),
                    ),

                    enabledBorder:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(18),
                      borderSide:
                      BorderSide(
                        color:
                        Colors.white10,
                      ),
                    ),

                    focusedBorder:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(18),

                      borderSide:
                      const BorderSide(
                        color:
                        Colors.white24,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 26.h),

                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius:
                      BorderRadius.circular(12),
                      gradient:
                      const LinearGradient(
                        colors: [
                          Color(0xff38B6FF),
                          Color(0xffC53DFF),
                          Color(0xffFF2F74),
                        ],
                      ),
                    ),

                    child: ElevatedButton(
                      onPressed:
                      isSubmitting
                          ? null
                          : _submit,
                      style:
                      ElevatedButton.styleFrom(
                        backgroundColor:
                        Colors.transparent,
                        shadowColor:
                        Colors.transparent,
                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(30),
                        ),
                      ),

                      child: isSubmitting
                          ? const SizedBox(
                        height: 22,
                        width: 22,
                        child:
                        CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : Text(
                        "Submit",
                        style: TextStyle(
                          color:
                          Colors.white,
                          fontWeight:
                          FontWeight.w700,
                          fontSize:
                          20.sp,
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 10.h),

              ],
            ),
          ),
        ),
      ),
    );
  }
}