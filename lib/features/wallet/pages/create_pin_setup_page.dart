import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class CreatePinSetupPage extends StatefulWidget {
  const CreatePinSetupPage({super.key});

  @override
  State<CreatePinSetupPage> createState() =>
      _CreatePinSetupPageState();
}

class _CreatePinSetupPageState extends State<CreatePinSetupPage> {
  final TextEditingController pinController =
  TextEditingController();

  bool isConfirmStep = false;
  bool isObscured = true;
  bool isLoading = false;

  String createdPin = '';

  bool get canContinue =>
      pinController.text.length == 4;

  @override
  void dispose() {
    pinController.dispose();
    super.dispose();
  }

  // ============================================================
  // PIN INPUT
  // ============================================================

  void _addDigit(String digit) {
    if (pinController.text.length >= 4 || isLoading) {
      return;
    }

    setState(() {
      pinController.text += digit;
    });
  }

  void _removeDigit() {
    if (pinController.text.isEmpty || isLoading) {
      return;
    }

    setState(() {
      pinController.text = pinController.text.substring(
        0,
        pinController.text.length - 1,
      );
    });
  }

  // ============================================================
  // NEXT / CONFIRM
  // ============================================================

  void _handleButton() {
    if (!canContinue || isLoading) {
      return;
    }

    if (!isConfirmStep) {
      _goToConfirmStep();
    } else {
      _confirmPin();
    }
  }

  void _goToConfirmStep() {
    createdPin = pinController.text;

    setState(() {
      isConfirmStep = true;

      // Clear field for confirmation.
      pinController.clear();

      // Reset visibility.
      isObscured = true;
    });
  }

  Future<void> _confirmPin() async {
    final confirmPin = pinController.text;

    if (createdPin.length != 4 ||
        confirmPin.length != 4) {
      return;
    }

    // ==========================================================
    // PIN MISMATCH
    // ==========================================================

    if (createdPin != confirmPin) {

      _showError('PINs do not match. Please try again.');

      setState(() {
        pinController.clear();
        isObscured = true;
      });

      return;
    }

    // ==========================================================
    // PIN MATCH
    // ==========================================================

    setState(() {
      isLoading = true;
    });

    try {

      final bool success = await _createPinApi(
        pin: createdPin,
        confirmPin: confirmPin,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
      });

      if (success) {
        _showSuccessDialog();
      } else {
        _showError(
          'Unable to setup your PIN. Please try again.',
        );
      }
    } catch (e) {

      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
      });

      _showError(
        'Something went wrong. Please try again.',
      );
    }
  }


  Future<bool> _createPinApi({
    required String pin,
    required String confirmPin,
  }) async {

    return true;
  }

  // ============================================================
  // ERROR
  // ============================================================

  void _showError(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              color: Colors.white,
            ),
          ),
          backgroundColor: const Color(0xff252525),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.symmetric(
            horizontal: 20.w,
            vertical: 20.h,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      );
  }

  // ============================================================
  // SUCCESS POPUP
  // ============================================================

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(
            horizontal: 12.w,
          ),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              24.w,
              34.h,
              24.w,
              24.h,
            ),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: const Color(0xff282828),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // KEY ICON
                SizedBox(
                  width: 60.w,
                  height: 60.w,
                  child: CustomPaint(
                    painter: _KeyPainter(),
                  ),
                ),

                SizedBox(height: 25.h),

                Text(
                  'Wallet PIN setup successful',
                  textAlign: TextAlign.center,
                  style:
                  AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(height: 10.h),

                Text(
                  'Now you can use this PIN during sending '
                      'money to everyone.',
                  textAlign: TextAlign.center,
                  style:
                  AppTypography.bodyMedium.copyWith(
                    color: Colors.white60,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                  ),
                ),

                SizedBox(height: 28.h),

                GestureDetector(
                  onTap: () {
                    Navigator.of(dialogContext).pop();

                    // Go back from Create PIN flow.
                    if (mounted) {
                      context.pop();
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    height: 52.h,
                    decoration: BoxDecoration(
                      color: const Color(0xffff1765),
                      borderRadius:
                      BorderRadius.circular(18.r),
                    ),
                    child: Center(
                      child: Text(
                        'Done',
                        style:
                        AppTypography.bodyMedium.copyWith(
                          color: Colors.white,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // UI
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),

            Expanded(
              child: Column(
                children: [
                  SizedBox(height: 35.h),

                  _buildKeyIcon(),

                  SizedBox(height: 22.h),

                  Text(
                    isConfirmStep
                        ? 'Confirm your PIN'
                        : 'Enter a 4 digit PIN',
                    style:
                    AppTypography.bodyMedium.copyWith(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  SizedBox(height: 22.h),

                  _buildPinField(),

                  const Spacer(),

                  _buildActionButton(),

                  _buildKeypad(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 70.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(
                left: 22.w,
              ),
              child: GestureDetector(
                onTap: isLoading
                    ? null
                    : () {
                  if (isConfirmStep) {
                    setState(() {
                      isConfirmStep = false;
                      pinController.text =
                          createdPin;
                      isObscured = true;
                    });
                  } else {
                    context.pop();
                  }
                },
                child: Icon(
                  Icons.arrow_back,
                  color: isLoading
                      ? Colors.white38
                      : Colors.white,
                  size: 25.w,
                ),
              ),
            ),
          ),

          Text(
            'PIN setup',
            style:
            AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // KEY ICON
  // ============================================================

  Widget _buildKeyIcon() {
    return SizedBox(
      width: 60.w,
      height: 60.w,
      child: CustomPaint(
        painter: _KeyPainter(),
      ),
    );
  }

  // ============================================================
  // PIN FIELD
  // ============================================================

  Widget _buildPinField() {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 12.w,
      ),
      child: TextField(
        controller: pinController,
        readOnly: true,
        obscureText: isObscured,
        textAlign: TextAlign.left,
        style: TextStyle(
          color: Colors.white,
          fontSize: 22.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: 3,
        ),
        decoration: InputDecoration(
          hintText: '*****',
          hintStyle: TextStyle(
            color: Colors.white,
            fontSize: 22.sp,
            fontWeight: FontWeight.w700,
            letterSpacing: 3,
          ),
          filled: true,
          fillColor: const Color(0xff171717),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 24.w,
            vertical: 19.h,
          ),
          suffixIcon: IconButton(
            onPressed: isLoading
                ? null
                : () {
              setState(() {
                isObscured = !isObscured;
              });
            },
            icon: Icon(
              isObscured
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: isLoading
                  ? Colors.white38
                  : Colors.white,
              size: 25.w,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(18.r),
            borderSide: const BorderSide(
              color: Color(0xff303030),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(18.r),
            borderSide: const BorderSide(
              color: Color(0xff303030),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // NEXT / CONFIRM BUTTON
  // ============================================================

  Widget _buildActionButton() {
    final enabled = canContinue && !isLoading;

    return GestureDetector(
      onTap: enabled ? _handleButton : null,
      child: Container(
        width: double.infinity,
        height: 50.h,
        margin: EdgeInsets.symmetric(
          horizontal: 0.w,
        ),
        decoration: BoxDecoration(
          gradient: enabled
              ? const LinearGradient(
            colors: [
              Color(0xff24A8F0),
              Color(0xffB83FE3),
              Color(0xffff1765),
            ],
          )
              : null,
          color: enabled
              ? null
              : const Color(0xff202020),
        ),
        child: Center(
          child: isLoading
              ? SizedBox(
            width: 23.w,
            height: 23.w,
            child:
            const CircularProgressIndicator(
              strokeWidth: 2.5,
              color: Colors.white,
            ),
          )
              : Row(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              Text(
                isConfirmStep
                    ? 'Confirm'
                    : 'Next',
                style:
                AppTypography.bodyMedium
                    .copyWith(
                  color: enabled
                      ? Colors.white
                      : Colors.white38,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),

              SizedBox(width: 12.w),

              Icon(
                Icons.arrow_forward,
                color: enabled
                    ? Colors.white
                    : Colors.white38,
                size: 25.w,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // KEYPAD
  // ============================================================

  Widget _buildKeypad() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        10.w,
        15.h,
        10.w,
        12.h,
      ),
      color: const Color(0xff111111),
      child: Column(
        children: [
          Row(
            children: [
              _key('1'),
              _key('2'),
              _key('3'),
            ],
          ),

          SizedBox(height: 7.h),

          Row(
            children: [
              _key('4'),
              _key('5'),
              _key('6'),
            ],
          ),

          SizedBox(height: 7.h),

          Row(
            children: [
              _key('7'),
              _key('8'),
              _key('9'),
            ],
          ),

          SizedBox(height: 7.h),

          Row(
            children: [
              const Spacer(),
              _key('0'),
              _deleteKey(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _key(String value) {
    return Expanded(
      child: Container(
        height: 50.h,
        margin: EdgeInsets.symmetric(
          horizontal: 3.w,
        ),
        child: Material(
          color: Colors.black,
          borderRadius:
          BorderRadius.circular(14.r),
          child: InkWell(
            borderRadius:
            BorderRadius.circular(14.r),
            onTap: isLoading
                ? null
                : () {
              _addDigit(value);
            },
            child: Center(
              child: Text(
                value,
                style:
                AppTypography.bodyMedium.copyWith(
                  color: isLoading
                      ? Colors.white38
                      : Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _deleteKey() {
    return Expanded(
      child: Container(
        height: 61.h,
        margin: EdgeInsets.symmetric(
          horizontal: 3.w,
        ),
        child: Material(
          color: Colors.black,
          borderRadius:
          BorderRadius.circular(14.r),
          child: InkWell(
            borderRadius:
            BorderRadius.circular(14.r),
            onTap: isLoading
                ? null
                : _removeDigit,
            child: Center(
              child: Icon(
                Icons.backspace_outlined,
                color: isLoading
                    ? Colors.white38
                    : Colors.white,
                size: 23.w,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ================================================================
// KEY PAINTER
// ================================================================

class _KeyPainter extends CustomPainter {
  @override
  void paint(
      Canvas canvas,
      Size size,
      ) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final center = Offset(
      size.width * 0.62,
      size.height * 0.35,
    );

    final radius = size.width * 0.27;

    canvas.drawCircle(
      center,
      radius,
      paint,
    );

    canvas.drawCircle(
      center,
      radius * 0.18,
      paint,
    );

    final path = Path();

    path.moveTo(
      center.dx - radius * 0.65,
      center.dy + radius * 0.65,
    );

    path.lineTo(
      size.width * 0.20,
      size.height * 0.78,
    );

    path.lineTo(
      size.width * 0.17,
      size.height * 0.94,
    );

    path.lineTo(
      size.width * 0.38,
      size.height * 0.91,
    );

    path.lineTo(
      size.width * 0.43,
      size.height * 0.76,
    );

    path.lineTo(
      size.width * 0.58,
      size.height * 0.62,
    );

    canvas.drawPath(
      path,
      paint,
    );
  }

  @override
  bool shouldRepaint(
      covariant CustomPainter oldDelegate,
      ) {
    return false;
  }
}