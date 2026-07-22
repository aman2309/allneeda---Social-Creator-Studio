
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class RulesBottomSheet extends StatelessWidget {
  const RulesBottomSheet({
    super.key,
    required this.rules,
  });

  final String rules;

  @override
  Widget build(BuildContext context) {
    final List<String> rulesList = rules
        .split(RegExp(r'\r?\n'))
        .where((e) => e.trim().isNotEmpty)
        .toList();

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * .65,
        ),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(34.r),
          ),
        ),
        child: Column(
          children: [
            SizedBox(height: 10.h),

            Container(
              width: 48.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(100.r),
              ),
            ),

            SizedBox(height: 20.h),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Row(
                children: [
                  Text(
                    "Rules",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const Spacer(),

                  InkWell(
                    borderRadius: BorderRadius.circular(100),
                    onTap: () => Navigator.pop(context),
                    child: Padding(
                      padding: EdgeInsets.all(4.w),
                      child: Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 28.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 18.h),

            Divider(
              color: Colors.white10,
              height: 1,
            ),

            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  24.w,
                  24.h,
                  24.w,
                  24.h,
                ),
                child: SingleChildScrollView(
                  child: rulesList.isEmpty
                      ? Text(
                    "No rules available.",
                    style: GoogleFonts.poppins(
                      color: Colors.white70,
                      fontSize: 16.sp,
                    ),
                  )
                      : Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: List.generate(
                      rulesList.length,
                          (index) {
                        return Padding(
                          padding:
                          EdgeInsets.only(bottom: 20.h),
                          child: Row(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${index + 1}.",
                                style:
                                GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 17.sp,
                                  fontWeight:
                                  FontWeight.w500,
                                ),
                              ),

                              SizedBox(width: 10.w),

                              Expanded(
                                child: Text(
                                  rulesList[index],
                                  style:
                                  GoogleFonts.poppins(
                                    color:
                                    Colors.white70,
                                    fontSize: 17.sp,
                                    height: 1.45,
                                    fontWeight:
                                    FontWeight.w400,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}