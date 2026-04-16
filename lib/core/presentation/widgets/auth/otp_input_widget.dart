import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// OTP input widget with 4 digit boxes
class OtpInputWidget extends StatefulWidget {
  const OtpInputWidget({super.key, required this.onChanged, this.length = 4});

  final void Function(String) onChanged;
  final int length;

  @override
  State<OtpInputWidget> createState() => _OtpInputWidgetState();
}

class _OtpInputWidgetState extends State<OtpInputWidget> {
  final List<TextEditingController> _controllers = [];
  final List<FocusNode> _focusNodes = [];
  String _otpValue = '';

  void setOtp(String otp) {
    final digits = otp.replaceAll(RegExp(r'[^0-9]'), '');

    for (int i = 0; i < widget.length; i++) {
      if (i < digits.length) {
        _controllers[i].text = digits[i];
      } else {
        _controllers[i].clear();
      }
    }

    _updateOtpValue();
  }
  @override
  void initState() {
    super.initState();
    for (int i = 0; i < widget.length; i++) {
      _controllers.add(TextEditingController());
      _focusNodes.add(FocusNode());
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _onChanged(int index, String value) {
    if (value.length > 1) {
      // Handle paste
      _handlePaste(value);
      return;
    }

    if (value.isNotEmpty) {
      // Move to next field when digit is entered
      if (index < widget.length - 1) {
        _focusNodes[index + 1].requestFocus();
      }
    } else {
      // Move to previous field when digit is deleted
      if (index > 0) {
        _focusNodes[index - 1].requestFocus();
      }
    }

    _updateOtpValue();
  }

  void _handlePaste(String pastedValue) {
    // Extract only digits
    final digits = pastedValue.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.isEmpty) return;

    // Fill the boxes with pasted digits
    for (int i = 0; i < widget.length && i < digits.length; i++) {
      _controllers[i].text = digits[i];
    }

    // Move focus to last filled box or first empty box
    int lastFilledIndex = (digits.length < widget.length)
        ? digits.length
        : widget.length - 1;
    _focusNodes[lastFilledIndex].requestFocus();

    _updateOtpValue();
  }

  void _updateOtpValue() {
    final newValue = _controllers.map((c) => c.text).join();
    if (newValue != _otpValue) {
      _otpValue = newValue;
      widget.onChanged(_otpValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.length, (index) {
        return Padding(
          padding: EdgeInsets.only(right: index < widget.length - 1 ? 30.w : 0),
          child: _buildOtpBox(index),
        );
      }),
    );
  }

  Widget _buildOtpBox(int index) {
    final isFilled = _controllers[index].text.isNotEmpty;
    final isActive = _focusNodes[index].hasFocus;

    return GestureDetector(
      onTap: () {
        _focusNodes[index].requestFocus();
      },
      child: SizedBox(
        width: 46.w,
        height: 46.h,
        // decoration: BoxDecoration(
        //   color: isFilled || isActive
        //       ? const Color(0xFFE7E7E7)
        //       : const Color(0xFFF4F4F4),
        //   border: Border.all(
        //     color: isFilled || isActive
        //         ? AppColors.brandRed
        //         : const Color(0xFF999999),
        //     width: 0.5.w,
        //   ),
        //   borderRadius: BorderRadius.circular(6.r),
        // ),
        child: Center(
          child: TextField(
            controller: _controllers[index],
            focusNode: _focusNodes[index],
            textAlign: TextAlign.center,

            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(1),
            ],
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              filled: true,
              fillColor: Color(0xFFE7E7E7),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6.r),
                borderSide: BorderSide(color: Colors.grey, width: 0.5.w),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6.r),
                borderSide: BorderSide(color: AppColors.brandRed, width: 0.5.w),
              ),
              errorBorder: InputBorder.none,
            ),
            onChanged: (value) => _onChanged(index, value),
            onSubmitted: (value) {
              if (value.isNotEmpty && index < widget.length - 1) {
                _focusNodes[index + 1].requestFocus();
              }
            },
          ),
        ),
      ),
    );
  }
}
