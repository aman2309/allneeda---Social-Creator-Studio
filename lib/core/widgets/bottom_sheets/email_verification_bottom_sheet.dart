import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../themes/app_colors.dart';
import '../../themes/app_typography.dart';

/// Bottom sheet for email verification with 6-digit code
class EmailVerificationBottomSheet extends StatefulWidget {
  const EmailVerificationBottomSheet({super.key, required this.email});

  final String email;

  static Future<bool?> show(BuildContext context, {required String email}) {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => EmailVerificationBottomSheet(email: email),
    );
  }

  @override
  State<EmailVerificationBottomSheet> createState() =>
      _EmailVerificationBottomSheetState();
}

class _EmailVerificationBottomSheetState
    extends State<EmailVerificationBottomSheet> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  int _currentIndex = 0;
  bool _isVerifyEnabled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[0].requestFocus();
    });
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  bool _isUpdatingControllers = false;

  void _onCodeChanged(int index, String value) {
    if (_isUpdatingControllers) return;

    // Handle paste operation (multiple characters)
    if (value.length > 1) {
      _isUpdatingControllers = true;
      // Take only the first character for current field
      final firstChar = value[0];
      _controllers[index].text = firstChar;

      // Distribute remaining characters to next fields
      int remainingIndex = index + 1;
      for (int i = 1; i < value.length && remainingIndex < 6; i++) {
        _controllers[remainingIndex].text = value[i];
        remainingIndex++;
      }
      _isUpdatingControllers = false;

      // Focus on the last filled field or next empty field
      Future.microtask(() {
        if (remainingIndex < 6) {
          _focusNodes[remainingIndex].requestFocus();
        } else {
          _focusNodes[5].requestFocus();
        }
      });
    } else if (value.length == 1 && index < 5) {
      // Move to next field when single character is entered
      Future.microtask(() {
        _focusNodes[index + 1].requestFocus();
      });
    }

    _checkVerifyEnabled();
  }

  void _onBackspace(int index) {
    if (index > 0) {
      // Clear previous field and move focus to it
      _controllers[index - 1].text = '';
      Future.microtask(() {
        _focusNodes[index - 1].requestFocus();
      });
      _checkVerifyEnabled();
    }
  }

  void _checkVerifyEnabled() {
    final allFilled = _controllers.every((c) => c.text.isNotEmpty);
    setState(() {
      _isVerifyEnabled = allFilled;
    });
  }

  void _onVerify() {
    final code = _controllers.map((c) => c.text).join();
    if (code.length == 6) {
      Navigator.of(context).pop(true);
    }
  }

  void _onSendNewCode() {
    // TODO: Implement resend code logic
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('New code sent')));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 14.h),
              _HeaderSection(onClose: () => Navigator.of(context).pop(false)),
              SizedBox(height: 15.h),
              _InstructionsSection(email: widget.email),
              SizedBox(height: 20.h),
              _CodeInputSection(
                controllers: _controllers,
                focusNodes: _focusNodes,
                currentIndex: _currentIndex,
                onIndexChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                onCodeChanged: _onCodeChanged,
                onBackspace: _onBackspace,
              ),
              SizedBox(height: 20.h),
              _SendNewCodeLink(onTap: _onSendNewCode),
              SizedBox(height: 20.h),
              _VerifyButton(
                isEnabled: _isVerifyEnabled,
                onTap: _isVerifyEnabled ? _onVerify : null,
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            'Verify your email',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 19.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
        GestureDetector(
          onTap: onClose,
          child: Container(
            width: 30.w,
            height: 30.w,
            decoration: BoxDecoration(
              color: const Color(0xFF38383A),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.close, size: 14.w, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _InstructionsSection extends StatelessWidget {
  const _InstructionsSection({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 65.h,
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(16.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 17.w),
      child: Center(
        child: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w400,
              color: Colors.white.withValues(alpha: 0.5),
              letterSpacing: 0.2,
              height: 1.4,
            ),
            children: [
              const TextSpan(text: 'Enter the 6-digit code we sent to '),
              TextSpan(
                text: email,
                style: AppTypography.bodySmall.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.2,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CodeInputSection extends StatefulWidget {
  const _CodeInputSection({
    required this.controllers,
    required this.focusNodes,
    required this.currentIndex,
    required this.onIndexChanged,
    required this.onCodeChanged,
    required this.onBackspace,
  });

  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final int currentIndex;
  final ValueChanged<int> onIndexChanged;
  final void Function(int index, String value) onCodeChanged;
  final ValueChanged<int> onBackspace;

  @override
  State<_CodeInputSection> createState() => _CodeInputSectionState();
}

class _CodeInputSectionState extends State<_CodeInputSection> {
  @override
  void initState() {
    super.initState();
    for (var i = 0; i < widget.focusNodes.length; i++) {
      widget.focusNodes[i].addListener(() {
        if (widget.focusNodes[i].hasFocus) {
          widget.onIndexChanged(i);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < 3; i++) ...[
          _CodeInputField(
            controller: widget.controllers[i],
            focusNode: widget.focusNodes[i],
            isActive: widget.currentIndex == i,
            onChanged: (value) => widget.onCodeChanged(i, value),
            onBackspace: () => widget.onBackspace(i),
          ),
          if (i < 2) SizedBox(width: 10.w),
        ],
        SizedBox(width: 10.w),
        Text(
          '-',
          style: AppTypography.bodyLarge.copyWith(
            fontSize: 19.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        SizedBox(width: 10.w),
        for (int i = 3; i < 6; i++) ...[
          _CodeInputField(
            controller: widget.controllers[i],
            focusNode: widget.focusNodes[i],
            isActive: widget.currentIndex == i,
            onChanged: (value) => widget.onCodeChanged(i, value),
            onBackspace: () => widget.onBackspace(i),
          ),
          if (i < 5) SizedBox(width: 10.w),
        ],
      ],
    );
  }
}

class _CodeInputField extends StatelessWidget {
  const _CodeInputField({
    required this.controller,
    required this.focusNode,
    required this.isActive,
    this.onChanged,
    this.onBackspace,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isActive;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onBackspace;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44.w,
      height: 44.w,
      child: Container(
        decoration: BoxDecoration(
          color: isActive ? null : const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(10.r),
          gradient: isActive
              ? const LinearGradient(
                  colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                )
              : null,
        ),
        child: Container(
          margin: isActive ? EdgeInsets.all(2.w) : EdgeInsets.zero,
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(isActive ? 8.r : 10.r),
          ),
          child: Focus(
            onKeyEvent: (node, event) {
              if (event is KeyDownEvent &&
                  event.logicalKey == LogicalKeyboardKey.backspace &&
                  controller.text.isEmpty) {
                onBackspace?.call();
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            },
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              textAlign: TextAlign.center,
              textAlignVertical: TextAlignVertical.center,
              keyboardType: TextInputType.number,
              maxLength: 1,
              style: AppTypography.bodyLarge.copyWith(
                fontSize: 19.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: onChanged,
              decoration: InputDecoration(
                counterText: '',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12.w,
                  vertical: 14.h,
                ),
                isDense: true,
                border: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SendNewCodeLink extends StatelessWidget {
  const _SendNewCodeLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ShaderMask(
        shaderCallback: (bounds) => const LinearGradient(
          colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
        ).createShader(bounds),
        child: Text(
          'Send a new code',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _VerifyButton extends StatelessWidget {
  const _VerifyButton({required this.isEnabled, required this.onTap});

  final bool isEnabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 51.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
        ),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10.r),
          child: Opacity(
            opacity: isEnabled ? 1.0 : 0.5,
            child: Center(
              child: Text(
                'Verify',
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
