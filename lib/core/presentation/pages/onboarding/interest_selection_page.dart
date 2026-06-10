
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/utils/onboarding_interest_storage.dart';


class InterestSelectionPage extends StatefulWidget {
  const InterestSelectionPage({super.key});

  @override
  State<InterestSelectionPage> createState() =>
      _InterestSelectionPageState();
}

class _InterestSelectionPageState extends State<InterestSelectionPage> {
  final Set<int> _selectedIds = {};
  List<dynamic> _interests = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _getInterests();
  }

  Future<void> _getInterests() async {
    try {
      final response = await http.get(
        Uri.parse(
            "https://flyweistechnologies.com/api/api/v2/Interest/getAll"),
      );

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        setState(() {
          _interests = data['data'];
          _loading = false;
        });
      } else {
        _loading = false;
      }
    } catch (e) {
      _loading = false;
    }
  }

  void _toggle(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),

      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 20.h),

            /// TITLE
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                children: [
                  Text(
                    "Choose what you like",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    "Your feed will be personalized based on what you like.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,fontWeight: FontWeight.w400
                      // color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24.h),

            /// LIST
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 12.w,
                    runSpacing: 12.h,
                    children: _interests.map((item) {
                      final id = item['interest_id'];
                      final name = item['name'];
                      final isSelected =
                      _selectedIds.contains(id);

                      return GestureDetector(
                        onTap: () => _toggle(id),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 10.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                            BorderRadius.circular(30.r),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.black
                                  : Colors.grey.shade300,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                name,
                                style: GoogleFonts.poppins(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Icon(
                                isSelected
                                    ? Icons.check
                                    : Icons.add,
                                size: 18.w,
                                color: Colors.black,
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),

            /// ✅ BOTTOM BUTTONS (EXACT LIKE IMAGE)
            Container(
              padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 20.h),
              child: Row(
                children: [
                  /// SKIP (LEFT)
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        context.go(AppRoutes.auth);
                      },
                      child: Container(
                        height: 50.h,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "Skip",
                          style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: 12.w),

                  /// NEXT (RIGHT)
                  Expanded(
                    child: GestureDetector(
                      onTap: _selectedIds.isEmpty
                          ? null
                          : () async {
                        await OnboardingInterestStorage
                            .saveInterests(
                          _selectedIds
                              .map((e) => e.toString())
                              .toList(),
                        );

                        if (mounted) {
                          context.go(AppRoutes.auth);
                        }
                      },
                      child: Container(
                        height: 50.h,
                        decoration: BoxDecoration(
                          color: _selectedIds.isEmpty
                              ? Colors.grey.shade300
                              : const Color(0xFFFF2E63),
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _selectedIds.isEmpty
                              ? "Next"
                              : "Next (${_selectedIds.length})",
                          style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: _selectedIds.isEmpty
                                ? Colors.black
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}