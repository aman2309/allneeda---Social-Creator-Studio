import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../network/api_client.dart';
import '../../../../network/api_endpoints.dart';
import '../../../../themes/app_colors.dart';
import '../../../../widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

class RequestPayoutDialog extends StatefulWidget {
  const RequestPayoutDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (dialogContext) => const RequestPayoutDialog(),
    );
  }

  @override
  State<RequestPayoutDialog> createState() => _RequestPayoutDialogState();
}

/// Maps display labels to API payment type values
const Map<String, String> _paymentTypeApiMap = {
  'Credit/Debit Card': 'credit_debit_card',
  'Digital Wallet': 'digital_wallet',
  'Bank Transfer': 'bank_transfer',
  'Cryptocurrency': 'cryptocurrency',
};

class _RequestPayoutDialogState extends State<RequestPayoutDialog> {
  final _amountController = TextEditingController();
  final _accountInfoController = TextEditingController();
  String? _selectedPaymentType;
  bool _isSubmitting = false;

  String? _amountError;
  String? _paymentTypeError;
  String? _accountInfoError;

  final List<String> _paymentTypes = [
    'Credit/Debit Card',
    'Digital Wallet',
    'Bank Transfer',
    'Cryptocurrency',
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _accountInfoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 19.w),
      child: Container(
        width: 337.w,
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20.r,
              offset: Offset(0, 3.h),
            ),
          ],
        ),
        child: Stack(
          children: [
                // Close button
                Positioned(
                  right: 17.96.w,
                  top: 17.96.h,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 32.w,
                      height: 32.h,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: 20.w,
                        color: const Color(0xFF030213),
                      ),
                    ),
                  ),
                ),
                // Content
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: 33.96.h),
                      // Title
                      Text(
                        'Request Payout',
                        style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF030213),
                          height: 1.0,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16.h),
                      // Description
                      Text(
                        'Enter your payout details below. Funds typically arrive within 3-5 business days.',
                        style: GoogleFonts.poppins(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF030213).withOpacity(0.5),
                          height: 1.0,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 20.h),
                      // Form fields
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              SizedBox(height: 5.h),
                              // Amount field
                              _buildAmountField(),
                              SizedBox(height: 16.h),
                              // Payment Type dropdown
                              _buildPaymentTypeDropdown(),
                              SizedBox(height: 16.h),
                              // Account Information field
                              _buildAccountInfoField(),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),
                      // Submit button
                      _buildSubmitButton(),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }

  bool _validateForm() {
    String? amountError;
    String? paymentTypeError;
    String? accountInfoError;

    final amountText = _amountController.text.trim();
    if (amountText.isEmpty) {
      amountError = 'Amount is required';
    } else {
      final amount = double.tryParse(amountText);
      if (amount == null || amount <= 0) {
        amountError = 'Enter a valid amount greater than 0';
      }
    }

    if (_selectedPaymentType == null || _selectedPaymentType!.isEmpty) {
      paymentTypeError = 'Please select a payment type';
    }

    final accountInfo = _accountInfoController.text.trim();
    if (accountInfo.isEmpty) {
      accountInfoError = 'Account information is required';
    } else {
      final validationError = _validateAccountInfo(accountInfo, _selectedPaymentType);
      if (validationError != null) {
        accountInfoError = validationError;
      }
    }

    setState(() {
      _amountError = amountError;
      _paymentTypeError = paymentTypeError;
      _accountInfoError = accountInfoError;
    });
    return amountError == null && paymentTypeError == null && accountInfoError == null;
  }

  /// Validates account info based on selected payment type
  String? _validateAccountInfo(String value, String? paymentType) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Account information is required';

    switch (paymentType) {
      case 'Bank Transfer':
        // Bank account: digits, optional spaces, 8-34 chars (IBAN or local format)
        if (!RegExp(r'^[0-9\s\-]{8,34}$').hasMatch(trimmed)) {
          return 'Enter a valid bank account number (8-34 digits)';
        }
        final digitsOnly = trimmed.replaceAll(RegExp(r'[\s\-]'), '');
        if (digitsOnly.length < 8) {
          return 'Account number must be at least 8 digits';
        }
        break;
      case 'Digital Wallet':
        // Email or phone for digital wallets
        final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
        final phoneRegex = RegExp(r'^\+?[0-9\s\-]{10,20}$');
        if (!emailRegex.hasMatch(trimmed) && !phoneRegex.hasMatch(trimmed)) {
          return 'Enter a valid email or phone number';
        }
        break;
      case 'Credit/Debit Card':
        // Card number: 12-19 digits, optional spaces
        final cardDigits = trimmed.replaceAll(RegExp(r'[\s\-]'), '');
        if (!RegExp(r'^[0-9]{12,19}$').hasMatch(cardDigits)) {
          return 'Enter a valid card number (12-19 digits)';
        }
        break;
      case 'Cryptocurrency':
        // Crypto wallet: alphanumeric, 26-64 chars (BTC/ETH typical)
        if (!RegExp(r'^[a-zA-Z0-9]{26,64}$').hasMatch(trimmed)) {
          return 'Enter a valid cryptocurrency wallet address';
        }
        break;
      default:
        // Generic: email or alphanumeric account
        final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
        final accountRegex = RegExp(r'^[a-zA-Z0-9\-]{6,34}$');
        if (!emailRegex.hasMatch(trimmed) && !accountRegex.hasMatch(trimmed)) {
          return 'Enter a valid email or account number';
        }
    }
    return null;
  }

  Widget _buildAmountField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Amount',
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF030213),
            height: 1.0,
          ),
        ),
        SizedBox(height: 7.5.h),
        AppTextField(
          controller: _amountController,
          hintText: 'enter amount',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          height: 40.h,
          borderColor: _amountError != null ? Colors.red : const Color(0xFFCCCCCC),
          fillColor: Colors.white,
          textColor: const Color(0xFF030213),
          onChanged: (_) {
            if (_amountError != null) setState(() => _amountError = null);
          },
        ),
        if (_amountError != null) ...[
          SizedBox(height: 4.h),
          Text(
            _amountError!,
            style: GoogleFonts.poppins(
              fontSize: 10.sp,
              color: Colors.red,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPaymentTypeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Type',
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF030213),
            height: 1.0,
          ),
        ),
        SizedBox(height: 7.5.h),
        Container(
          height: 40.h,
          padding: EdgeInsets.symmetric(horizontal: 14.25.w),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: _paymentTypeError != null ? Colors.red : const Color(0xFFCCCCCC),
              width: 1.w,
            ),
            borderRadius: BorderRadius.circular(6.r),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedPaymentType,
              isExpanded: true,
              hint: Text(
                'select payment type',
                style: GoogleFonts.poppins(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF616161),
                ),
              ),
              icon: Icon(
                Icons.arrow_drop_down,
                size: 24.w,
                color: const Color(0xFF030213),
              ),
              items: _paymentTypes.map((String type) {
                return DropdownMenuItem<String>(
                  value: type,
                  child: Text(
                    type,
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF030213),
                    ),
                  ),
                );
              }).toList(),
              onChanged: (String? value) {
                setState(() {
                  _selectedPaymentType = value;
                  _paymentTypeError = null;
                });
              },
            ),
          ),
        ),
        if (_paymentTypeError != null) ...[
          SizedBox(height: 4.h),
          Text(
            _paymentTypeError!,
            style: GoogleFonts.poppins(
              fontSize: 10.sp,
              color: Colors.red,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAccountInfoField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Account Information',
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF030213),
            height: 1.0,
          ),
        ),
        SizedBox(height: 7.5.h),
        AppTextField(
          controller: _accountInfoController,
          hintText: 'email or account number',
          keyboardType: TextInputType.emailAddress,
          height: 40.h,
          borderColor: _accountInfoError != null ? Colors.red : const Color(0xFFCCCCCC),
          fillColor: Colors.white,
          textColor: const Color(0xFF030213),
          onChanged: (_) {
            if (_accountInfoError != null) setState(() => _accountInfoError = null);
          },
        ),
        if (_accountInfoError != null) ...[
          SizedBox(height: 4.h),
          Text(
            _accountInfoError!,
            style: GoogleFonts.poppins(
              fontSize: 10.sp,
              color: Colors.red,
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _submitPayoutRequest() async {
    if (!_validateForm()) return;
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      final amount = double.tryParse(_amountController.text.trim()) ?? 0;
      final accountNumber = _accountInfoController.text.trim();
      final paymentType = _selectedPaymentType != null
          ? (_paymentTypeApiMap[_selectedPaymentType!] ?? _selectedPaymentType)
          : '';

      await ApiClient.instance.post(
        ApiEndpoints.createPayout,
        data: {
          'accountNumber': accountNumber,
          'paymentType': paymentType,
          'amount': amount,
        },
      );

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payout request submitted successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit payout: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Widget _buildSubmitButton() {
    return GestureDetector(
      onTap: _isSubmitting ? null : _submitPayoutRequest,
      child: Container(
        width: 298.w,
        height: 34.h,
        decoration: BoxDecoration(
          gradient: _isSubmitting
              ? LinearGradient(
                  colors: [
                    Colors.grey.shade400,
                    Colors.grey.shade500,
                  ],
                )
              : const LinearGradient(
                  colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
                ),
          borderRadius: BorderRadius.circular(400.r),
        ),
        alignment: Alignment.center,
        child: _isSubmitting
            ? SizedBox(
                width: 20.w,
                height: 20.h,
                child: const ThemedLoader(useLightColor: true, strokeWidth: 2),
              )
            : Text(
                'Submit Request',
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  height: 1.0,
                  letterSpacing: 0.07,
                ),
              ),
      ),
    );
  }
}

