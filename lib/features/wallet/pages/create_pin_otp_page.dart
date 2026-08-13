import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

import '../controller/wallet_pin_controller.dart';

class CreatePinOtpPage extends StatefulWidget {
  final String? email;
  final String? phoneNumber;
  final WalletPinController controller;

  const CreatePinOtpPage({
    super.key,
    this.email,
    this.phoneNumber,
    required this.controller,
  });

  @override
  State<CreatePinOtpPage> createState() =>
      _CreatePinOtpPageState();
}

class _CreatePinOtpPageState
    extends State<CreatePinOtpPage> {

  late final TextEditingController otpController;

  bool get isEmail =>
      widget.email != null &&
          widget.email!.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();

    // IMPORTANT:
    // Use controller's OTP controller.
    // Do NOT create another OTP controller.
    otpController = widget.controller.otpController;

  }


  @override
  void dispose() {

    // IMPORTANT:
    // Do NOT dispose otpController here.
    // WalletPinController owns it.
    super.dispose();
  }

  // ============================================================
  // MASKED DESTINATION
  // ============================================================

  String _maskedEmail() {
    final email = widget.email?.trim() ?? '';

    if (email.isEmpty) {
      return '';
    }

    final parts = email.split('@');

    if (parts.length != 2) {
      return email;
    }

    final username = parts.first;
    final domain = parts.last;

    if (username.length <= 2) {
      return '${'*' * username.length}@$domain';
    }

    final visibleLast =
    username.substring(username.length - 2);

    return '${'*' * (username.length - 2)}'
        '$visibleLast@$domain';
  }

  String _maskedPhone() {
    // Prefer API maskedDestination.
    if (widget.controller.maskedDestination
        .trim()
        .isNotEmpty) {
      return widget.controller.maskedDestination;
    }

    final phone =
        widget.phoneNumber?.trim() ?? '';

    if (phone.isEmpty) {
      return '';
    }

    if (phone.length <= 4) {
      return phone;
    }

    return '${'*' * (phone.length - 4)}'
        '${phone.substring(phone.length - 4)}';
  }

  String _verificationTarget() {
    // API gives the correct masked destination.
    if (widget.controller.maskedDestination
        .trim()
        .isNotEmpty) {
      return widget.controller.maskedDestination;
    }

    if (isEmail) {
      return _maskedEmail();
    }

    return _maskedPhone();
  }

  // ============================================================
  // OTP INPUT
  // ============================================================

  void _onOtpChanged(String value) {
    widget.controller.updateOtp(value);
  }

  // ============================================================
  // VERIFY OTP
  // ============================================================

  Future<void> _verifyOtp() async {
    FocusScope.of(context).unfocus();

    final controller =
        widget.controller;

    final enteredOtp =
    controller.otpCode.trim();

    if (enteredOtp.length != 6) {
      _showError(
        'Please enter a valid 6 digit verification code.',
      );
      return;
    }

    if (controller.otpId == null) {
      _showError(
        'Verification session not found. Please start again.',
      );
      return;
    }

    if (controller.remainingSeconds <= 0) {
      _showError(
        'Verification code has expired. Please request a new code.',
      );
      return;
    }

    if (controller.isVerifyingOtp) {
      return;
    }

    // ==========================================================
    // REAL API VALIDATION
    // ==========================================================

    final success =
    await controller.verifyOtp();

    if (!mounted) return;

    if (!success) {
      _showError(
        controller.otpError ??
            'Invalid verification code.',
      );

      return;
    }



    // IMPORTANT:
    // Pass SAME WalletPinController to setup page.
    context.push(
      AppRoutes.createPinSetup,
      extra: controller,
    );
  }

  // ============================================================
  // RESEND OTP
  // ============================================================

  Future<void> _resendOtp() async {
    final controller =
        widget.controller;

    if (controller.isSendingOtp) {
      return;
    }

    final success =
    await controller.resendOtp();

    if (!mounted) return;

    if (!success) {
      _showError(
        controller.otpError ??
            'Unable to resend verification code.',
      );
      return;
    }

    otpController.clear();

    debugPrint('');
    debugPrint(
      '========================================',
    );
    debugPrint(
      '🔄 [CREATE PIN] OTP RESENT',
    );
    debugPrint(
      '📌 OTP ID: ${controller.otpId}',
    );
    debugPrint(
      '🔑 API DEBUG OTP: ${controller.devCode}',
    );
    debugPrint(
      '⏳ EXPIRES: ${controller.expiresInSeconds}',
    );
    debugPrint(
      '========================================',
    );

    setState(() {});
  }

  // ============================================================
  // ERROR
  // ============================================================

  void _showError(String message) {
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
          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(12.r),
          ),
        ),
      );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final controller =
            widget.controller;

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
                            'Enter verification code',
                            style:
                            AppTypography.bodyMedium
                                .copyWith(
                              color: Colors.white,
                              fontSize: 18.sp,
                              fontWeight:
                              FontWeight.w700,
                            ),
                          ),

                          SizedBox(height: 8.h),

                          // ==================================================
                          // DESCRIPTION
                          // ==================================================

                          Text(
                            isEmail
                                ? 'We sent you an email with 6 digit '
                                'verification code to'
                                '${_verificationTarget()}. '
                                'Enter the code here to'
                                'continue.'
                                : 'We sent you a SMS with 6 digit '
                                'verification code to'
                                '${_verificationTarget()}. '
                                'Enter the code here to'
                                'continue.',
                            style:
                            AppTypography.bodyMedium
                                .copyWith(
                              color: Colors.white54,
                              fontSize: 15.sp,
                              height: 1.5,
                            ),
                          ),

                          SizedBox(height: 25.h),

                          // ==================================================
                          // OTP FIELD
                          // ==================================================

                          _buildOtpField(),

                          // ==================================================
                          // ERROR
                          // ==================================================

                          if (controller.otpError != null &&
                              controller.otpError!
                                  .trim()
                                  .isNotEmpty) ...[
                            SizedBox(height: 10.h),

                            Padding(
                              padding:
                              EdgeInsets.symmetric(
                                horizontal: 4.w,
                              ),
                              child: Text(
                                controller.otpError!,
                                style: TextStyle(
                                  color:
                                  const Color(
                                    0xffFF4D6D,
                                  ),
                                  fontSize: 13.sp,
                                ),
                              ),
                            ),
                          ],

                          SizedBox(height: 40.h),

                          // ==================================================
                          // CONTINUE
                          // ==================================================

                          _buildContinueButton(
                            controller,
                          ),

                          SizedBox(height: 25.h),

                          // ==================================================
                          // TIMER
                          // ==================================================

                          _buildTimer(
                            controller,
                          ),

                          SizedBox(height: 15.h),

                          // ==================================================
                          // API DEBUG OTP
                          // ==================================================

                          _buildDebugOtp(
                            controller,
                          ),

                          SizedBox(height: 20.h),

                          // ==================================================
                          // RESEND
                          // ==================================================

                          if (controller.remainingSeconds <=
                              0)
                            _buildResendButton(
                              controller,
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
      },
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
            'Create PIN',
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
  // OTP FIELD
  // ============================================================

  Widget _buildOtpField() {
    return TextField(
      controller: otpController,
      keyboardType:
      TextInputType.number,
      textAlign: TextAlign.center,
      autofocus: true,
      maxLength: 6,
      inputFormatters: [
        FilteringTextInputFormatter
            .digitsOnly,
        LengthLimitingTextInputFormatter(
          6,
        ),
      ],
      onChanged: _onOtpChanged,
      style: TextStyle(
        color: Colors.white,
        fontSize: 18.sp,
      ),
      decoration: InputDecoration(
        counterText: '',
        hintText:
        'Enter the code here',
        hintStyle: TextStyle(
          color: Colors.white54,
          fontSize: 17.sp,
        ),
        filled: true,
        fillColor:
        const Color(0xff171717),
        contentPadding:
        EdgeInsets.symmetric(
          horizontal: 24.w,
          vertical: 20.h,
        ),
        enabledBorder:
        OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(
            18.r,
          ),
          borderSide:
          const BorderSide(
            color: Color(0xff303030),
          ),
        ),
        focusedBorder:
        OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(
            18.r,
          ),
          borderSide:
          const BorderSide(
            color: Color(0xff444444),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // CONTINUE BUTTON
  // ============================================================

  Widget _buildContinueButton(
      WalletPinController controller) {
    final enabled =
        controller.otpCode.length == 6 &&
            controller.remainingSeconds > 0 &&
            controller.otpId != null &&
            !controller.isVerifyingOtp;

    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: ElevatedButton(
        onPressed:
        enabled ? _verifyOtp : null,
        style:
        ElevatedButton.styleFrom(
          backgroundColor: enabled
              ? const Color(0xffFF246B)
              : const Color(0xff202020),
          disabledBackgroundColor:
          const Color(0xff202020),
          disabledForegroundColor:
          const Color(0xff777777),
          elevation: 0,
          shape:
          RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(
              16.r,
            ),
          ),
        ),
        child: controller.isVerifyingOtp
            ? SizedBox(
          width: 22.w,
          height: 22.w,
          child:
          const CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : Text(
          'Continue',
          style:
          AppTypography
              .bodyMedium
              .copyWith(
            color: enabled
                ? Colors.white
                : Colors.white38,
            fontSize: 18.sp,
            fontWeight:
            FontWeight.w700,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // TIMER
  // ============================================================

  Widget _buildTimer(
      WalletPinController controller) {
    return Center(
      child: Text(
        'Expires in: '
            '${controller.formattedRemainingTime}',
        style:
        AppTypography.bodyMedium
            .copyWith(
          color: Colors.white,
          fontSize: 16.sp,
        ),
      ),
    );
  }

  // ============================================================
  // DEBUG OTP
  // ============================================================

  Widget _buildDebugOtp(
      WalletPinController controller) {
    if (controller.devCode == null ||
        controller.devCode!
            .trim()
            .isEmpty) {
      return const SizedBox.shrink();
    }

    return Center(
      child: Container(
        padding:
        EdgeInsets.symmetric(
          horizontal: 12.w,
          vertical: 7.h,
        ),
        decoration:
        BoxDecoration(
          color:
          const Color(0xff151515),
          borderRadius:
          BorderRadius.circular(
            8.r,
          ),
        ),
        child: Text(
          'DEBUG OTP: ${controller.devCode}',
          style:
          AppTypography.bodyMedium
              .copyWith(
            color: Colors.white54,
            fontSize: 12.sp,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // RESEND
  // ============================================================

  Widget _buildResendButton(
      WalletPinController controller) {
    return Center(
      child: GestureDetector(
        onTap: controller.isSendingOtp
            ? null
            : _resendOtp,
        child: Text(
          controller.isSendingOtp
              ? 'Sending...'
              : 'Resend code',
          style:
          AppTypography.bodyMedium
              .copyWith(
            color:
            const Color(0xffFF246B),
            fontSize: 15.sp,
            fontWeight:
            FontWeight.w600,
          ),
        ),
      ),
    );
  }
}