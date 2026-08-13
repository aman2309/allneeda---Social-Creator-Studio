import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../controller/wallet_pin_controller.dart';

class UpdatePinPage extends StatefulWidget {
  const UpdatePinPage({super.key});

  @override
  State<UpdatePinPage> createState() => _UpdatePinPageState();
}

enum _PinField {
  current,
  newPin,
  confirm,
}

class _UpdatePinPageState extends State<UpdatePinPage> {
  // ---------------------------------------------------------------------------
  // PIN CONTROLLERS
  // ---------------------------------------------------------------------------

  final TextEditingController _currentPinController =
  TextEditingController();

  final TextEditingController _newPinController =
  TextEditingController();

  final TextEditingController _confirmPinController =
  TextEditingController();

  // ---------------------------------------------------------------------------
  // SCREEN STATE
  // ---------------------------------------------------------------------------

  /// false = enter PINs screen
  /// true  = review / confirm screen
  bool _showReviewScreen = false;

  /// Active field for custom keypad.
  _PinField _activeField = _PinField.current;

  /// Review screen eye state.
  bool _reviewPinVisible = true;

  // ---------------------------------------------------------------------------
  // LIFECYCLE
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final controller = context.read<WalletPinController>();

      controller.clearUpdatePinData();

      setState(() {
        _activeField = _PinField.current;
        _showReviewScreen = false;
        _reviewPinVisible = true;
      });
    });
  }

  @override
  void dispose() {
    _currentPinController.dispose();
    _newPinController.dispose();
    _confirmPinController.dispose();

    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Consumer<WalletPinController>(
      builder: (context, controller, _) {
        return Scaffold(
          backgroundColor: Colors.black,
          resizeToAvoidBottomInset: false,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(),

                Expanded(
                  child: _showReviewScreen
                      ? _buildReviewContent(controller)
                      : _buildInputContent(controller),
                ),

                _buildKeypad(),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // HEADER
  // ---------------------------------------------------------------------------

  Widget _buildHeader() {
    return SizedBox(
      height: 60.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (_showReviewScreen) {
                  setState(() {
                    _showReviewScreen = false;
                    _reviewPinVisible = true;
                    _activeField = _PinField.confirm;
                  });
                  return;
                }

                context.pop();
              },
              child: SizedBox(
                width: 52.w,
                height: 52.h,
                child: Center(
                  child: Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 22.w,
                  ),
                ),
              ),
            ),
          ),

          Text(
            "Update PIN",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // INPUT SCREEN
  // ---------------------------------------------------------------------------

  Widget _buildInputContent(
      WalletPinController controller,
      ) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 0.w,
      ),
      child: Column(
        children: [
          SizedBox(height: 8.h),

          _buildKeyIcon(),

          SizedBox(height: 16.h),

          _buildPinField(
            label: "Enter your current PIN",
            controller: _currentPinController,
            obscure: !controller.isCurrentPinVisible,
            onEyeTap: controller.toggleCurrentPinVisibility,
            field: _PinField.current,
          ),

          SizedBox(height: 14.h),

          _buildPinField(
            label: "Enter your new PIN",
            controller: _newPinController,
            obscure: !controller.isNewPinVisible,
            onEyeTap: controller.toggleNewPinVisibility,
            field: _PinField.newPin,
          ),

          SizedBox(height: 14.h),

          _buildPinField(
            label: "Confirm your new PIN",
            controller: _confirmPinController,
            obscure: !controller.isConfirmNewPinVisible,
            onEyeTap: controller.toggleConfirmNewPinVisibility,
            field: _PinField.confirm,
          ),

          if (controller.updatePinError != null)
            Padding(
              padding: EdgeInsets.only(
                top: 6.h,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  controller.updatePinError!,
                  style: TextStyle(
                    color: const Color(0xffff4d6d),
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),

          SizedBox(height: 12.h),

          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: controller.isUpdatingPin
                ? null
                : (){
              context.push(
                AppRoutes.createPinEnterPhoneEmail,
              );
            },
            child: Text(
              "Forgot PIN ?",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xffff176b),
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const Spacer(),

          _buildNextButton(controller),

          SizedBox(height: 7.h),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // REVIEW SCREEN
  // ---------------------------------------------------------------------------

  Widget _buildReviewContent(
      WalletPinController controller,
      ) {
    final String newPin = _newPinController.text;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 0.w,
      ),
      child: Column(
        children: [
          SizedBox(height: 28.h),

          _buildKeyIcon(),

          SizedBox(height: 14.h),

          Text(
            "Confirm your PIN",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              height: 1.1,
            ),
          ),

          SizedBox(height: 18.h),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),

            child: _buildReviewPinField(
              pin: newPin,
            ),
          ),

          const Spacer(),

          _buildConfirmButton(controller),

          SizedBox(height: 7.h),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // KEY ICON
  // ---------------------------------------------------------------------------

  Widget _buildKeyIcon() {
    return SizedBox(
      width: 60.w,
      height: 60.w,
      child: Image.asset(
        "assets/images/key.png",
        fit: BoxFit.contain,
        color: Colors.white,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // NORMAL PIN FIELD
  // ---------------------------------------------------------------------------

  Widget _buildPinField({
    required String label,
    required TextEditingController controller,
    required bool obscure,
    required VoidCallback onEyeTap,
    required _PinField field,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              height: 1.0,
            ),
          ),

          SizedBox(height: 9.h),

          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (_showReviewScreen) return;

              setState(() {
                _activeField = field;
              });
            },
            child: Container(
              height: 50.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xff111111),
                borderRadius: BorderRadius.circular(12.r),

                // Fixed Figma border.
                // No focus color.
                // No blue.
                // No purple.
                // No white focus border.
                border: Border.all(
                  color: const Color(0xff2d2d2d),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: 20.w,
                      ),
                      child: Text(
                        _maskedValue(
                          controller.text,
                          obscure,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21.sp,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1.5,
                          height: 1,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(
                    width: 52.w,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      onPressed: onEyeTap,
                      icon: Icon(
                        obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: Colors.white,
                        size: 23.w,
                      ),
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

  // ---------------------------------------------------------------------------
  // REVIEW PIN FIELD
  // ---------------------------------------------------------------------------

  Widget _buildReviewPinField({
    required String pin,
  }) {
    return Container(
      height: 72.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xff111111),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: const Color(0xff2d2d2d),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                left: 20.w,
              ),
              child: Text(
                _reviewPinVisible
                    ? pin
                    : "•" * pin.length,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),

          SizedBox(
            width: 56.w,
            child: IconButton(
              padding: EdgeInsets.zero,
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
              onPressed: () {
                setState(() {
                  _reviewPinVisible =
                  !_reviewPinVisible;
                });
              },
              icon: Icon(
                _reviewPinVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Colors.white,
                size: 24.w,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // MASK
  // ---------------------------------------------------------------------------

  String _maskedValue(
      String value,
      bool obscure,
      ) {
    if (value.isEmpty) {
      return "";
    }

    if (!obscure) {
      return value;
    }

    return "•" * value.length;
  }

  // ---------------------------------------------------------------------------
  // NEXT BUTTON
  // ---------------------------------------------------------------------------

  Widget _buildNextButton(
      WalletPinController controller,
      ) {
    final bool enabled =
        _currentPinController.text.length == 4 &&
            _newPinController.text.length == 4 &&
            _confirmPinController.text.length == 4 &&
            _newPinController.text ==
                _confirmPinController.text;

    return _gradientButton(
      title: "Next",
      enabled: enabled,
      loading: false,
      onTap: enabled
          ? _goToReview
          : null,
    );
  }

  // ---------------------------------------------------------------------------
  // CONFIRM BUTTON
  // ---------------------------------------------------------------------------

  Widget _buildConfirmButton(
      WalletPinController controller,
      ) {
    return _gradientButton(
      title: "Confirm",
      enabled: !controller.isUpdatingPin,
      loading: controller.isUpdatingPin,
      onTap: controller.isUpdatingPin
          ? null
          : _confirmUpdate,
    );
  }

  // ---------------------------------------------------------------------------
  // GRADIENT BUTTON
  // ---------------------------------------------------------------------------

  Widget _gradientButton({
    required String title,
    required bool enabled,
    required bool loading,
    required VoidCallback? onTap,
  }) {
    return SizedBox(

      width: double.infinity,
      height: 50.h,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              gradient: enabled
                  ? const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xff299ff1),
                  Color(0xffb33bc2),
                  Color(0xffff246b),
                ],
              )
                  : const LinearGradient(
                colors: [
                  Color(0xff242424),
                  Color(0xff242424),
                ],
              ),
            ),
            child: Center(
              child: loading
                  ? SizedBox(
                width: 20.w,
                height: 20.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: enabled
                          ? Colors.white
                          : const Color(0xff777777),
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: enabled
                        ? Colors.white
                        : const Color(0xff777777),
                    size: 24.w,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // NEXT -> REVIEW
  // ---------------------------------------------------------------------------

  void _goToReview() {
    final controller =
    context.read<WalletPinController>();

    if (_currentPinController.text.length != 4) {
      return;
    }

    if (_newPinController.text.length != 4) {
      return;
    }

    if (_confirmPinController.text.length != 4) {
      return;
    }

    if (_newPinController.text !=
        _confirmPinController.text) {
      return;
    }

    // Keep controller values synchronized.
    controller.updateCurrentPin(
      _currentPinController.text,
    );

    controller.updateNewPin(
      _newPinController.text,
    );

    controller.updateConfirmNewPin(
      _confirmPinController.text,
    );

    setState(() {
      _showReviewScreen = true;
      _reviewPinVisible = true;
    });
  }

  // ---------------------------------------------------------------------------
  // CONFIRM -> UPDATE PIN API
  // ---------------------------------------------------------------------------

  Future<void> _confirmUpdate() async {
    final controller =
    context.read<WalletPinController>();

    final String currentPin =
        _currentPinController.text;

    final String newPin =
        _newPinController.text;

    final String confirmPin =
        _confirmPinController.text;

    if (currentPin.length != 4 ||
        newPin.length != 4 ||
        confirmPin.length != 4) {
      return;
    }

    if (newPin != confirmPin) {
      return;
    }

    controller.updateCurrentPin(currentPin);
    controller.updateNewPin(newPin);
    controller.updateConfirmNewPin(confirmPin);

    final bool success =
    await controller.updatePin();

    if (!mounted) return;

    if (success) {
      _showSuccessDialog();
    }
  }

  // ---------------------------------------------------------------------------
  // CUSTOM KEYPAD
  // ---------------------------------------------------------------------------

  Widget _buildKeypad() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        10.w,
        9.h,
        10.w,
        10.h,
      ),
      color: const Color(0xff111111),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _key('1'),
              _key('2'),
              _key('3'),
            ],
          ),

          SizedBox(height: 5.h),

          Row(
            children: [
              _key('4'),
              _key('5'),
              _key('6'),
            ],
          ),

          SizedBox(height: 5.h),

          Row(
            children: [
              _key('7'),
              _key('8'),
              _key('9'),
            ],
          ),

          SizedBox(height: 5.h),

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

  // ---------------------------------------------------------------------------
  // NUMBER KEY
  // ---------------------------------------------------------------------------

  Widget _key(String value) {
    return Expanded(
      child: Container(
        height: 48.h,
        margin: EdgeInsets.symmetric(
          horizontal: 3.w,
        ),
        child: Material(
          color: Colors.black,
          borderRadius: BorderRadius.circular(12.r),
          child: InkWell(
            borderRadius: BorderRadius.circular(12.r),
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            onTap: () {
              _addDigit(value);
            },
            child: Center(
              child: Text(
                value,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // DELETE KEY
  // ---------------------------------------------------------------------------

  Widget _deleteKey() {
    return Expanded(
      child: Container(
        height: 48.h,
        margin: EdgeInsets.symmetric(
          horizontal: 3.w,
        ),
        child: Material(
          color: Colors.black,
          borderRadius: BorderRadius.circular(12.r),
          child: InkWell(
            borderRadius: BorderRadius.circular(12.r),
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            onTap: _removeDigit,
            child: Center(
              child: Icon(
                Icons.backspace_outlined,
                color: Colors.white,
                size: 21.w,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // ADD DIGIT
  // ---------------------------------------------------------------------------

  void _addDigit(String value) {
    final controller =
    context.read<WalletPinController>();

    if (controller.isUpdatingPin ||
        _showReviewScreen) {
      return;
    }

    switch (_activeField) {
    // -----------------------------------------------------------------------
    // CURRENT PIN
    // -----------------------------------------------------------------------

      case _PinField.current:
        if (_currentPinController.text.length >= 4) {
          return;
        }

        _currentPinController.text += value;

        controller.updateCurrentPin(
          _currentPinController.text,
        );

        if (_currentPinController.text.length == 4) {
          setState(() {
            _activeField = _PinField.newPin;
          });
        } else {
          setState(() {});
        }

        break;

    // -----------------------------------------------------------------------
    // NEW PIN
    // -----------------------------------------------------------------------

      case _PinField.newPin:
        if (_newPinController.text.length >= 4) {
          return;
        }

        _newPinController.text += value;

        controller.updateNewPin(
          _newPinController.text,
        );

        if (_newPinController.text.length == 4) {
          setState(() {
            _activeField = _PinField.confirm;
          });
        } else {
          setState(() {});
        }

        break;

    // -----------------------------------------------------------------------
    // CONFIRM PIN
    // -----------------------------------------------------------------------

      case _PinField.confirm:
        if (_confirmPinController.text.length >= 4) {
          return;
        }

        _confirmPinController.text += value;

        controller.updateConfirmNewPin(
          _confirmPinController.text,
        );

        setState(() {});

        break;
    }
  }

  // ---------------------------------------------------------------------------
  // REMOVE DIGIT
  // ---------------------------------------------------------------------------

  void _removeDigit() {
    final controller =
    context.read<WalletPinController>();

    if (controller.isUpdatingPin ||
        _showReviewScreen) {
      return;
    }

    switch (_activeField) {
    // -----------------------------------------------------------------------
    // CURRENT PIN
    // -----------------------------------------------------------------------

      case _PinField.current:
        if (_currentPinController.text.isEmpty) {
          return;
        }

        _currentPinController.text =
            _currentPinController.text.substring(
              0,
              _currentPinController.text.length - 1,
            );

        controller.updateCurrentPin(
          _currentPinController.text,
        );

        setState(() {});

        break;

    // -----------------------------------------------------------------------
    // NEW PIN
    // -----------------------------------------------------------------------

      case _PinField.newPin:
        if (_newPinController.text.isEmpty) {
          setState(() {
            _activeField = _PinField.current;
          });
          return;
        }

        _newPinController.text =
            _newPinController.text.substring(
              0,
              _newPinController.text.length - 1,
            );

        controller.updateNewPin(
          _newPinController.text,
        );

        setState(() {});

        break;

    // -----------------------------------------------------------------------
    // CONFIRM PIN
    // -----------------------------------------------------------------------

      case _PinField.confirm:
        if (_confirmPinController.text.isEmpty) {
          setState(() {
            _activeField = _PinField.newPin;
          });
          return;
        }

        _confirmPinController.text =
            _confirmPinController.text.substring(
              0,
              _confirmPinController.text.length - 1,
            );

        controller.updateConfirmNewPin(
          _confirmPinController.text,
        );

        setState(() {});

        break;
    }
  }

  // ---------------------------------------------------------------------------
  // FORGOT PIN
  // ---------------------------------------------------------------------------

  Future<void> onForgotPin() async {
    final controller =
    context.read<WalletPinController>();

    if (controller.isUpdatingPin ||
        controller.isSendingOtp) {
      return;
    }

    controller.startResetFlow();

    final bool sent = await controller.sendOtp(
      channel: "email",
    );

    if (!mounted) return;

    if (!sent) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            controller.otpError ??
                "Unable to send OTP.",
          ),
        ),
      );

      return;
    }

    /*
     * IMPORTANT:
     *
     * Keep your existing OTP verification route here.
     *
     * Example:
     *
     * context.push(
     *   AppRoutes.walletPinOtpVerification,
     * );
     *
     * Do not change your existing OTP API/controller.
     */
  }

  // ---------------------------------------------------------------------------
  // SUCCESS POPUP
  // ---------------------------------------------------------------------------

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
              18.w,
              20.h,
              18.w,
              24.h,
            ),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: const Color(0xff252525),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 50.w,
                  height: 50.w,
                  child: Image.asset(
                    "assets/images/key.png",
                    color: Colors.white,
                    fit: BoxFit.contain,
                  ),
                ),

                SizedBox(height: 22.h),

                Text(
                  "Wallet PIN updated successfully",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(height: 9.h),

                Text(
                  "Now you can use this PIN during sending money to everyone",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),

                SizedBox(height: 24.h),

                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();

                      if (mounted) {
                        context.pop();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                      const Color(0xffff176b),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(14.r),
                      ),
                    ),
                    child: Text(
                      "Done",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w600,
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