import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../controller/wallet_pin_controller.dart';

class WalletPinRecoverPage extends StatefulWidget {
  const WalletPinRecoverPage({super.key});

  @override
  State<WalletPinRecoverPage> createState() =>
      _WalletPinRecoverPageState();
}

class _WalletPinRecoverPageState
    extends State<WalletPinRecoverPage> {
  bool isConfirmStep = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<WalletPinController>(
      builder: (context, controller, _) {
        final bool canContinue = isConfirmStep
            ? controller.canCreatePin
            : controller.enteredPin.length == 4;

        return Scaffold(
          backgroundColor: Colors.black,
          resizeToAvoidBottomInset: false,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(controller),

                Expanded(
                  child: Column(
                    children: [
                      SizedBox(height: 35.h),

                      _buildKeyIcon(),

                      SizedBox(height: 22.h),

                      Text(
                        isConfirmStep
                            ? "Confirm your PIN"
                            : "Enter a 4 digit PIN",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      SizedBox(height: 22.h),

                      _buildPinField(controller),

                      if (controller.pinError != null) ...[
                        SizedBox(height: 10.h),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                          ),
                          child: Text(
                            controller.pinError!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: const Color(0xffff4d6d),
                              fontSize: 13.sp,
                            ),
                          ),
                        ),
                      ],

                      const Spacer(),

                      _buildActionButton(
                        controller,
                        canContinue,
                      ),

                      _buildKeypad(controller),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(
      WalletPinController controller,
      ) {
    return SizedBox(
      height: 70.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: 22.w),
              child: GestureDetector(
                onTap: controller.isCreatingPin
                    ? null
                    : () {
                  if (isConfirmStep) {
                    setState(() {
                      isConfirmStep = false;
                    });

                    controller.updateConfirmPin('');
                  } else {
                    context.pop();
                  }
                },
                child: Icon(
                  Icons.arrow_back,
                  color: controller.isCreatingPin
                      ? Colors.white38
                      : Colors.white,
                  size: 25.w,
                ),
              ),
            ),
          ),

          Text(
            "PIN setup",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyIcon() {
    return SizedBox(
      width: 60.w,
      height: 60.w,
      child: CustomPaint(
        painter: _KeyPainter(),
      ),
    );
  }

  Widget _buildPinField(
      WalletPinController controller,
      ) {
    final String pin = isConfirmStep
        ? controller.confirmPin
        : controller.enteredPin;

    final bool obscured = isConfirmStep
        ? controller.isConfirmPinVisible == false
        : controller.isPinVisible == false;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: TextField(
        readOnly: true,
        obscureText: obscured,
        controller: TextEditingController(text: pin),
        textAlign: TextAlign.left,
        style: TextStyle(
          color: Colors.white,
          fontSize: 22.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: 3,
        ),
        decoration: InputDecoration(
          hintText: "****",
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
            onPressed: controller.isCreatingPin
                ? null
                : () {
              if (isConfirmStep) {
                controller
                    .toggleConfirmPinVisibility();
              } else {
                controller.togglePinVisibility();
              }
            },
            icon: Icon(
              obscured
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: Colors.white,
              size: 25.w,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18.r),
            borderSide: const BorderSide(
              color: Color(0xff303030),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18.r),
            borderSide: const BorderSide(
              color: Color(0xff303030),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(
      WalletPinController controller,
      bool enabled,
      ) {
    final bool loading = controller.isCreatingPin;

    return GestureDetector(
      onTap: (!enabled || loading)
          ? null
          : () => _handleButton(controller),
      child: Container(
        width: double.infinity,
        height: 50.h,
        decoration: BoxDecoration(
          gradient: enabled && !loading
              ? const LinearGradient(
            colors: [
              Color(0xff24A8F0),
              Color(0xffB83FE3),
              Color(0xffff1765),
            ],
          )
              : null,
          color: enabled && !loading
              ? null
              : const Color(0xff202020),
        ),
        child: Center(
          child: loading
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
                    ? "Confirm"
                    : "Next",
                style: TextStyle(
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

  Future<void> _handleButton(
      WalletPinController controller,
      ) async {
    if (!isConfirmStep) {
      setState(() {
        isConfirmStep = true;
      });

      controller.updateConfirmPin('');
      return;
    }

    final bool success =
    await controller.createPin();

    if (!mounted) return;

    if (success) {
      _showSuccessDialog();
    }
  }

  Widget _buildKeypad(
      WalletPinController controller,
      ) {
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
              _key("1", controller),
              _key("2", controller),
              _key("3", controller),
            ],
          ),
          SizedBox(height: 7.h),
          Row(
            children: [
              _key("4", controller),
              _key("5", controller),
              _key("6", controller),
            ],
          ),
          SizedBox(height: 7.h),
          Row(
            children: [
              _key("7", controller),
              _key("8", controller),
              _key("9", controller),
            ],
          ),
          SizedBox(height: 7.h),
          Row(
            children: [
              const Spacer(),
              _key("0", controller),
              _deleteKey(controller),
            ],
          ),
        ],
      ),
    );
  }

  Widget _key(
      String value,
      WalletPinController controller,
      ) {
    return Expanded(
      child: Container(
        height: 50.h,
        margin: EdgeInsets.symmetric(horizontal: 3.w),
        child: Material(
          color: Colors.black,
          borderRadius: BorderRadius.circular(14.r),
          child: InkWell(
            borderRadius: BorderRadius.circular(14.r),
            onTap: controller.isCreatingPin
                ? null
                : () {
              final String current = isConfirmStep
                  ? controller.confirmPin
                  : controller.enteredPin;

              if (current.length >= 4) return;

              final String updated =
                  "$current$value";

              if (isConfirmStep) {
                controller.updateConfirmPin(updated);
              } else {
                controller.updateEnteredPin(updated);
              }
            },
            child: Center(
              child: Text(
                value,
                style: TextStyle(
                  color: Colors.white,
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

  Widget _deleteKey(
      WalletPinController controller,
      ) {
    return Expanded(
      child: Container(
        height: 61.h,
        margin: EdgeInsets.symmetric(horizontal: 3.w),
        child: Material(
          color: Colors.black,
          borderRadius: BorderRadius.circular(14.r),
          child: InkWell(
            borderRadius: BorderRadius.circular(14.r),
            onTap: controller.isCreatingPin
                ? null
                : () {
              final String current =
              isConfirmStep
                  ? controller.confirmPin
                  : controller.enteredPin;

              if (current.isEmpty) return;

              final String updated =
              current.substring(
                0,
                current.length - 1,
              );

              if (isConfirmStep) {
                controller.updateConfirmPin(updated);
              } else {
                controller.updateEnteredPin(updated);
              }
            },
            child: const Center(
              child: Icon(
                Icons.backspace_outlined,
                color: Colors.white,
                size: 23,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
          EdgeInsets.symmetric(horizontal: 12.w),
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
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildKeyIcon(),

                SizedBox(height: 25.h),

                Text(
                  "Wallet PIN setup successful",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(height: 10.h),

                Text(
                  "Now you can use this PIN during sending "
                      "money to everyone.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 15.sp,
                    height: 1.35,
                  ),
                ),

                SizedBox(height: 28.h),

                GestureDetector(
                  onTap: () {
                    Navigator.of(dialogContext).pop();

                    if (!mounted) return;

                    // Recover page → OTP page → Update PIN
                    context.pop();
                    context.pop();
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
                        "Done",
                        style: TextStyle(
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
}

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