import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_phone_field.dart';

import '../controller/wallet_pin_controller.dart';


class CreatePinEnterPhoneEmailPage extends StatefulWidget {
  const CreatePinEnterPhoneEmailPage({super.key});

  @override
  State<CreatePinEnterPhoneEmailPage> createState() =>
      _CreatePinEnterPhoneEmailPageState();
}

class _CreatePinEnterPhoneEmailPageState
    extends State<CreatePinEnterPhoneEmailPage> {
  // ============================================================
  // STATE
  // ============================================================

  bool isPhoneSelected = true;

  bool isLoading = false;

  final TextEditingController _emailController =
  TextEditingController();

  final TextEditingController _phoneController =
  TextEditingController();

  String _selectedCountryCode = '+1';

  String? _phoneError;
  String? _emailError;

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // ============================================================
  // VALIDATION
  // ============================================================

  bool get canContinue {
    if (isPhoneSelected) {
      return _phoneController.text.trim().isNotEmpty;
    }

    return _emailController.text.trim().isNotEmpty;
  }

  // ============================================================
  // CONTINUE
  // ============================================================

  Future<void> _continue() async {
    if (!canContinue || isLoading) {
      return;
    }

    FocusScope.of(context).unfocus();

    final controller =
    context.read<WalletPinController>();

    setState(() {
      isLoading = true;
    });

    try {
      final channel =
      isPhoneSelected ? 'phone' : 'email';

      // Keep same controller state.
      controller.selectChannel(channel);

      debugPrint(
        '========================================',
      );
      debugPrint(
        '🔐 [CREATE PIN] SEND OTP',
      );
      debugPrint(
        '🔐 Channel: $channel',
      );
      debugPrint(
        '========================================',
      );

      final success =
      await controller.sendOtp(
        channel: channel,
      );

      if (!mounted) {
        return;
      }

      if (!success) {
        final message =
            controller.otpError ??
                'Unable to send verification code.';

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor:
              const Color(0xff252525),
              behavior:
              SnackBarBehavior.floating,
              margin: EdgeInsets.symmetric(
                horizontal: 20.w,
                vertical: 20.h,
              ),
              shape:
              RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(12.r),
              ),
            ),
          );

        return;
      }

      // ==========================================================
      // IMPORTANT
      // Pass SAME controller instance to OTP page.
      // ==========================================================

      debugPrint(
        '✅ [CREATE PIN] OTP SENT',
      );
      debugPrint(
        'OTP ID: ${controller.otpId}',
      );
      debugPrint(
        'Masked: ${controller.maskedDestination}',
      );
      debugPrint(
        'Expires: ${controller.expiresInSeconds}',
      );
      debugPrint(
        'DEBUG OTP: ${controller.devCode}',
      );

      final query =
      isPhoneSelected
          ? 'phoneNumber=${Uri.encodeComponent(
        _phoneController.text.trim(),
      )}'
          : 'email=${Uri.encodeComponent(
        _emailController.text.trim(),
      )}';

      context.push(
        '${AppRoutes.createPinOtp}?$query',
        extra: controller,
      );
    } catch (e, stackTrace) {
      debugPrint(
        '❌ [CREATE PIN] SEND OTP ERROR: $e',
      );
      debugPrint(
        stackTrace.toString(),
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Something went wrong. Please try again.',
            ),
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 18.w,
          ),
          child: Column(
            children: [
              _buildHeader(context),

              Expanded(
                child: SingleChildScrollView(
                  physics:
                  const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 15.h),

                      // ==================================================
                      // TITLE
                      // ==================================================

                      Text(
                        "Verify it's you",
                        style:
                        AppTypography.bodyMedium
                            .copyWith(
                          color: Colors.white,
                          fontSize: 20.sp,
                          fontWeight:
                          FontWeight.w700,
                        ),
                      ),

                      SizedBox(height: 8.h),

                      // ==================================================
                      // DESCRIPTION
                      // ==================================================

                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text:
                              "To continue, please verify the email address or phone"
                                  "number that you signed up with so we can confirm the"
                                  "Allneeda account  ",
                            ),

                          ],
                        ),
                        style:
                        AppTypography.bodyMedium
                            .copyWith(
                          color: Colors.white54,
                          fontSize: 12.sp,
                          height: 1.5,
                        ),
                      ),

                      SizedBox(height: 35.h),

                      // ==================================================
                      // PHONE / EMAIL
                      // ==================================================

                      _buildVerificationTabs(),

                      SizedBox(height: 40.h),

                      // ==================================================
                      // PHONE
                      // ==================================================

                      if (isPhoneSelected) ...[
                        Center(
                          child: SizedBox(
                            width: double.infinity,
                            child:
                            AppPhoneField(
                              label: null,
                              hintText:
                              '+01234567895',
                              controller:
                              _phoneController,
                              initialCountryCode:
                              _selectedCountryCode,
                              onCountryCodeChanged:
                                  (code) {
                                setState(() {
                                  _selectedCountryCode =
                                      code;
                                });
                              },
                              onChanged: (value) {
                                setState(() {
                                  _phoneError = null;
                                });
                              },
                              height: 48.h,
                              useLightTheme: true,
                              errorText:
                              _phoneError,
                            ),
                          ),
                        ),
                      ]

                      // ==================================================
                      // EMAIL
                      // ==================================================

                      else ...[
                        Center(
                          child: SizedBox(
                            width: double.infinity,
                            height: 48.h,
                            child: TextField(
                              controller:
                              _emailController,
                              keyboardType:
                              TextInputType
                                  .emailAddress,
                              onChanged: (value) {
                                setState(() {
                                  _emailError = null;
                                });
                              },
                              style:
                              const TextStyle(
                                color: Colors.white,
                              ),
                              decoration:
                              InputDecoration(
                                hintText:
                                "Enter your email",
                                hintStyle:
                                TextStyle(
                                  color:
                                  Colors.white54,
                                  fontSize: 16.sp,
                                ),
                                filled: true,
                                fillColor:
                                Colors.black,
                                contentPadding:
                                EdgeInsets
                                    .symmetric(
                                  horizontal:
                                  20.w,
                                  vertical: 0,
                                ),
                                enabledBorder:
                                OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                      9.104.r),
                                  borderSide:
                                  const BorderSide(
                                    color: Color(
                                        0xFF2B2B2B),
                                  ),
                                ),
                                focusedBorder:
                                OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                      9.104.r),
                                  borderSide:
                                  const BorderSide(
                                    color: Color(
                                        0xFF444444),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],

                      SizedBox(height: 15.h),

                      // ==================================================
                      // CONTINUE
                      // EXACT LOGIN STYLE
                      // ==================================================

                      Container(
                        width: double.infinity,
                        height: 52.h,
                        decoration:
                        BoxDecoration(
                          borderRadius:
                          BorderRadius
                              .circular(
                              16.r),
                          gradient:
                          const LinearGradient(
                            begin: Alignment
                                .centerLeft,
                            end: Alignment
                                .centerRight,
                            colors: [
                              Color(0xFF299FF1),
                              Color(0xFFB33BC2),
                              Color(0xFFF9246B),
                            ],
                            stops: [
                              0.0,
                              0.5,
                              1.0,
                            ],
                          ),
                        ),
                        child: Material(
                          color:
                          Colors.transparent,
                          child: InkWell(
                            borderRadius:
                            BorderRadius
                                .circular(
                                16.r),
                            onTap:
                            isLoading
                                ? null
                                : _continue,
                            child: Center(
                              child: isLoading
                                  ? SizedBox(
                                width:
                                20.w,
                                height:
                                20.h,
                                child:
                                const CircularProgressIndicator(
                                  strokeWidth:
                                  2,
                                  color:
                                  Colors.white,
                                ),
                              )
                                  : Row(
                                mainAxisSize:
                                MainAxisSize
                                    .min,
                                children: [
                                  Text(
                                    "Continue",
                                    style:
                                    TextStyle(
                                      fontSize:
                                      16.sp,
                                      fontWeight:
                                      FontWeight
                                          .w600,
                                      color:
                                      Colors.white,
                                    ),
                                  ),
                                  SizedBox(
                                      width:
                                      12.w),
                                  Icon(
                                    Icons
                                        .arrow_forward_rounded,
                                    color:
                                    Colors.white,
                                    size:
                                    22.sp,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 30.h),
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

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader(
      BuildContext context) {
    return SizedBox(
      height: 70.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment:
            Alignment.centerLeft,
            child: GestureDetector(
              behavior:
              HitTestBehavior.opaque,
              onTap: () {
                FocusScope.of(context)
                    .unfocus();
                context.pop();
              },
              child: Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 25.w,
              ),
            ),
          ),

          Text(
            "Create PIN",
            style:
            AppTypography.bodyMedium
                .copyWith(
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight:
              FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // VERIFICATION TABS
  // ============================================================

  Widget _buildVerificationTabs() {
    return Row(
      children: [
        // ==========================================================
        // PHONE
        // ==========================================================

        Expanded(
          child: GestureDetector(
            behavior:
            HitTestBehavior.opaque,
            onTap: () {
              if (!isPhoneSelected) {
                setState(() {
                  isPhoneSelected = true;
                });
              }
            },
            child: Row(
              children: [
                Icon(
                  Icons.phone_outlined,
                  color: isPhoneSelected
                      ? Colors.white
                      : Colors.white54,
                  size: 28.w,
                ),

                SizedBox(width: 10.w),

                Text(
                  "Phone number",
                  style:
                  AppTypography
                      .bodyMedium
                      .copyWith(
                    color: isPhoneSelected
                        ? Colors.white
                        : Colors.white54,
                    fontSize: 14.sp,
                    fontWeight:
                    isPhoneSelected
                        ? FontWeight.w700
                        : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),

        SizedBox(width: 20.w),

        // ==========================================================
        // EMAIL
        // ==========================================================

        Expanded(
          child: GestureDetector(
            behavior:
            HitTestBehavior.opaque,
            onTap: () {
              if (isPhoneSelected) {
                setState(() {
                  isPhoneSelected = false;
                });
              }
            },
            child: Row(
              children: [
                Icon(
                  Icons.mail_outline,
                  color: !isPhoneSelected
                      ? Colors.white
                      : Colors.white54,
                  size: 28.w,
                ),

                SizedBox(width: 10.w),

                Text(
                  "Email",
                  style:
                  AppTypography
                      .bodyMedium
                      .copyWith(
                    color: !isPhoneSelected
                        ? Colors.white
                        : Colors.white54,
                    fontSize: 16.sp,
                    fontWeight:
                    !isPhoneSelected
                        ? FontWeight.w700
                        : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}