import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';

class EcommerceAddCardPage extends StatefulWidget {
  const EcommerceAddCardPage({super.key});

  @override
  State<EcommerceAddCardPage> createState() => _EcommerceAddCardPageState();
}

class _EcommerceAddCardPageState extends State<EcommerceAddCardPage> {
  final TextEditingController _cardHolderNameController =
      TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expireDateController = TextEditingController();
  final TextEditingController _cvcController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cardHolderNameController.text = 'Abhishek Raj';
    _cardNumberController.text = '2134';
    _expireDateController.text = '';
    _cvcController.text = '';
  }

  @override
  void dispose() {
    _cardHolderNameController.dispose();
    _cardNumberController.dispose();
    _expireDateController.dispose();
    _cvcController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _Header(onBack: () => context.pop()),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 32.h),
                    _CardHolderNameField(controller: _cardHolderNameController),
                    SizedBox(height: 32.h),
                    _CardNumberField(controller: _cardNumberController),
                    SizedBox(height: 32.h),
                    Row(
                      children: [
                        Expanded(
                          child: _ExpireDateField(
                            controller: _expireDateController,
                          ),
                        ),
                        SizedBox(width: 28.w),
                        Expanded(child: _CvcField(controller: _cvcController)),
                      ],
                    ),
                    SizedBox(height: 197.h),
                  ],
                ),
              ),
            ),
            _AddCardButton(
              onTap: () {
                // TODO: Process payment
                context.pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(22.w, 24.h, 22.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: Container(
              width: 45.w,
              height: 45.w,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(1000.r),
                border: Border.all(color: AppColors.brandRed, width: 1.w),
              ),
              child: Center(
                child: Icon(Icons.close, color: AppColors.brandRed, size: 20.w),
              ),
            ),
          ),
          Expanded(
            child: Text(
              'Add Card',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 17.sp,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ),
          SizedBox(width: 45.w),
        ],
      ),
    );
  }
}

class _CardHolderNameField extends StatelessWidget {
  const _CardHolderNameField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'card holder name',
          style: GoogleFonts.poppins(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(height: 12.h),
        Container(
          height: 62.h,
          width: 346.w,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: const Color(0xFFD9D9D9), width: 1.w),
          ),
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: TextField(
            controller: controller,
            style: GoogleFonts.poppins(
              fontSize: 16.sp,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF969696).withOpacity(0.9),
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              hintText: 'Abhishek Raj',
              hintStyle: GoogleFonts.poppins(
                fontSize: 16.sp,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF969696).withOpacity(0.9),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CardNumberField extends StatefulWidget {
  const _CardNumberField({required this.controller});

  final TextEditingController controller;

  @override
  State<_CardNumberField> createState() => _CardNumberFieldState();
}

class _CardNumberFieldState extends State<_CardNumberField> {
  void _formatCardNumber(String value) {
    final text = value.replaceAll(RegExp(r'[^\d]'), '');
    String formatted = '';
    for (int i = 0; i < text.length; i++) {
      if (i > 0 && i % 4 == 0) {
        formatted += '   ';
      }
      formatted += text[i];
    }
    final cursorPosition = formatted.length;
    widget.controller.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Card number',
          style: GoogleFonts.poppins(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(height: 12.h),
        Container(
          height: 62.h,
          width: 346.w,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: const Color(0xFFD9D9D9), width: 1.w),
          ),
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(16),
                  ],
                  style: GoogleFonts.poppins(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF969696).withOpacity(0.9),
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    hintText: '2134   _ _ _ _   _ _ _ _   _ _ _ _',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF969696).withOpacity(0.9),
                    ),
                  ),
                  onChanged: _formatCardNumber,
                ),
              ),
              Transform.rotate(
                angle: 1.5708,
                child: Container(width: 15.w, height: 1.h, color: Colors.black),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ExpireDateField extends StatefulWidget {
  const _ExpireDateField({required this.controller});

  final TextEditingController controller;

  @override
  State<_ExpireDateField> createState() => _ExpireDateFieldState();
}

class _ExpireDateFieldState extends State<_ExpireDateField> {
  void _formatExpireDate(String value) {
    final text = value.replaceAll(RegExp(r'[^\d]'), '');
    if (text.isEmpty) {
      widget.controller.value = const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    } else if (text.length <= 2) {
      widget.controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    } else {
      widget.controller.value = TextEditingValue(
        text:
            '${text.substring(0, 2)}/${text.substring(2, text.length > 6 ? 6 : text.length)}',
        selection: TextSelection.collapsed(
          offset: text.length > 2 ? text.length + 1 : text.length,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'expire date',
          style: GoogleFonts.poppins(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(height: 12.h),
        Container(
          height: 62.h,
          width: 159.w,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: const Color(0xFFD9D9D9), width: 1.w),
          ),
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: TextField(
            controller: widget.controller,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            style: GoogleFonts.poppins(
              fontSize: 16.sp,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF969696).withOpacity(0.5),
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              hintText: '02/yyyy',
              hintStyle: GoogleFonts.poppins(
                fontSize: 16.sp,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF969696).withOpacity(0.5),
              ),
            ),
            onChanged: _formatExpireDate,
          ),
        ),
      ],
    );
  }
}

class _CvcField extends StatelessWidget {
  const _CvcField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'cvc',
          style: GoogleFonts.poppins(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(height: 12.h),
        Container(
          height: 62.h,
          width: 159.w,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: const Color(0xFFD9D9D9), width: 1.w),
          ),
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            obscureText: true,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            style: GoogleFonts.poppins(
              fontSize: 16.sp,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF969696).withOpacity(0.5),
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              hintText: '***',
              hintStyle: GoogleFonts.poppins(
                fontSize: 16.sp,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF969696).withOpacity(0.5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AddCardButton extends StatelessWidget {
  const _AddCardButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 34.h),
      decoration: const BoxDecoration(color: Colors.white),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 350.w,
          height: 55.h,
          decoration: BoxDecoration(
            color: AppColors.brandRed,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Center(
            child: Text(
              'ADD CARD',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
