import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// OTP input widget with 4 digit boxes and SMS autofill support.
class OtpInputWidget extends StatefulWidget {
  const OtpInputWidget({super.key, required this.onChanged, this.length = 4});

  final void Function(String) onChanged;
  final int length;

  @override
  State<OtpInputWidget> createState() => OtpInputWidgetState();
}

class OtpInputWidgetState extends State<OtpInputWidget> {
  final List<TextEditingController> _controllers = [];
  final List<FocusNode> _focusNodes = [];
  final TextEditingController _autofillController = TextEditingController();
  final FocusNode _autofillFocusNode = FocusNode();
  String _otpValue = '';

  void setOtp(String otp) {
    _applyDigits(otp);
  }

  void clearOtp() {
    for (final controller in _controllers) {
      controller.clear();
    }
    _autofillController.clear();
    _otpValue = '';
    widget.onChanged('');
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
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    _autofillController.dispose();
    _autofillFocusNode.dispose();
    super.dispose();
  }

  void _onChanged(int index, String value) {
    if (value.length > 1) {
      _applyDigits(value);
      return;
    }

    if (value.isNotEmpty) {
      if (index < widget.length - 1) {
        _focusNodes[index + 1].requestFocus();
      }
    } else if (index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    _updateOtpValue();
  }

  void _applyDigits(String rawValue) {
    final digits = rawValue.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return;

    for (int i = 0; i < widget.length; i++) {
      if (i < digits.length) {
        _controllers[i].text = digits[i];
      } else {
        _controllers[i].clear();
      }
    }

    _autofillController.clear();
    _updateOtpValue();

    if (_otpValue.length >= widget.length) {
      _dismissKeyboard();
    }
  }

  void _dismissKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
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
    return AutofillGroup(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.length, (index) {
              return Padding(
                padding: EdgeInsets.only(
                  right: index < widget.length - 1 ? 30.w : 0,
                ),
                child: _buildOtpBox(index),
              );
            }),
          ),
          // Hidden field captures SMS one-time-code autofill from the keyboard.
          SizedBox(
            width: 1,
            height: 1,
            child: TextField(
              controller: _autofillController,
              focusNode: _autofillFocusNode,
              autofillHints: const [AutofillHints.oneTimeCode],
              keyboardType: TextInputType.number,
              enableSuggestions: false,
              autocorrect: false,
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                counterText: '',
              ),
              style: const TextStyle(
                color: Colors.transparent,
                fontSize: 1,
                height: 1,
              ),
              onChanged: (value) {
                if (value.length >= widget.length) {
                  _applyDigits(value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpBox(int index) {
    return GestureDetector(
      onTap: () => _focusNodes[index].requestFocus(),
      child: SizedBox(
        width: 46.w,
        height: 46.h,
        child: Center(
          child: TextField(
            controller: _controllers[index],
            focusNode: _focusNodes[index],
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            textInputAction: index == widget.length - 1
                ? TextInputAction.done
                : TextInputAction.next,
            autofillHints: index == 0
                ? const [AutofillHints.oneTimeCode]
                : null,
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
              fillColor: const Color(0xFFE7E7E7),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6.r),
                borderSide: BorderSide(color: Colors.grey, width: 0.5.w),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6.r),
                borderSide: BorderSide(
                  color: AppColors.brandRed,
                  width: 0.5.w,
                ),
              ),
              errorBorder: InputBorder.none,
            ),
            onChanged: (value) => _onChanged(index, value),
            onSubmitted: (value) {
              if (value.isNotEmpty && index < widget.length - 1) {
                _focusNodes[index + 1].requestFocus();
              } else if (index == widget.length - 1) {
                _dismissKeyboard();
              }
            },
          ),
        ),
      ),
    );
  }
}
