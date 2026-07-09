import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OptionsSection extends StatelessWidget {
  const OptionsSection({
    super.key,
    required this.controllers,
    required this.onAdd,
    required this.onRemove,
  });

  final List<TextEditingController> controllers;

  final VoidCallback onAdd;

  final Function(int index) onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xff151515),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xff2B2B2B),
        ),
      ),
      child: Column(
        children: [

          ...List.generate(
            controllers.length,
                (index) {

              return Padding(
                padding: EdgeInsets.only(bottom: 12.h),

                child: Row(
                  children: [

                    Expanded(
                      child: TextField(

                        controller: controllers[index],

                        style: const TextStyle(
                          color: Colors.white,
                        ),

                        decoration: InputDecoration(

                          hintText: "Enter the option",

                          hintStyle: const TextStyle(
                            color: Color(0xff7C7C7C),
                          ),

                          filled: true,

                          fillColor: const Color(0xff101010),

                          contentPadding:
                          EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 15.h,
                          ),

                          enabledBorder: OutlineInputBorder(

                            borderRadius:
                            BorderRadius.circular(14.r),

                            borderSide: const BorderSide(
                              color: Color(0xff2B2B2B),
                            ),
                          ),

                          focusedBorder: OutlineInputBorder(

                            borderRadius:
                            BorderRadius.circular(14.r),

                            borderSide: const BorderSide(
                              color: Colors.white24,
                            ),
                          ),
                        ),
                      ),
                    ),

                    if (index > 1)

                      Padding(
                        padding: EdgeInsets.only(left: 10.w),

                        child: InkWell(

                          onTap: () {

                            onRemove(index);

                          },

                          child: const Icon(
                            Icons.close,
                            color: Colors.red,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),

          SizedBox(height: 6.h),

          InkWell(

            onTap: onAdd,

            child: Container(

              width: 150.w,

              height: 46.h,

              decoration: BoxDecoration(

                borderRadius:
                BorderRadius.circular(14.r),

                border: Border.all(
                  color: const Color(0xff343434),
                ),
              ),

              child: Row(

                mainAxisAlignment:
                MainAxisAlignment.center,

                children: [

                  const Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 20,
                  ),

                  SizedBox(width: 8.w),

                  Text(
                    "Add option",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}