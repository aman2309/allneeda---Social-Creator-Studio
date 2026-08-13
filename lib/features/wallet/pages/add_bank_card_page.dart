import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/wallet/controller/wallet_controller.dart';
import 'package:mr_amani_customer_app/features/wallet/models/linked_account_model.dart';
import 'package:provider/provider.dart';

class AddBankCardPage extends StatefulWidget {
  const AddBankCardPage({
    super.key,
    this.account,
  });

  final LinkedAccountModel? account;

  @override
  State<AddBankCardPage> createState() =>
      _AddBankCardPageState();
}

class _AddBankCardPageState
    extends State<AddBankCardPage> {
  static const String _method = 'bank_card';

  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _cardNumberController;
  late final TextEditingController _expiryController;
  late final TextEditingController _cvcController;
  late final TextEditingController _zipController;

  String _country = 'United States';

  bool get isEditMode => widget.account != null;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.account?.accountHolderName ?? '',
    );

    _cardNumberController =
        TextEditingController();

    _expiryController =
        TextEditingController();

    _cvcController =
        TextEditingController();

    _zipController =
        TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvcController.dispose();
    _zipController.dispose();

    super.dispose();
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Consumer<WalletController>(
      builder: (
          context,
          controller,
          child,
          ) {
        final bool loading =
        isEditMode
            ? controller
            .isUpdateLinkedAccountLoading
            : controller
            .isAddLinkedAccountLoading;

        return Scaffold(
          backgroundColor: Colors.black,
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context),

                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      20.w,
                      8.h,
                      20.w,
                      24.h,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          _buildNameField(),

                          SizedBox(height: 28.h),

                          Text(
                            'Card information',
                            style:
                            AppTypography.bodyMedium
                                .copyWith(
                              color: Colors.white70,
                              fontSize: 16.sp,
                              fontWeight:
                              FontWeight.w600,
                            ),
                          ),

                          SizedBox(height: 12.h),

                          _buildCardInformation(),

                          SizedBox(height: 22.h),

                          Text(
                            'Billing address',
                            style:
                            AppTypography.bodyMedium
                                .copyWith(
                              color: Colors.white70,
                              fontSize: 16.sp,
                              fontWeight:
                              FontWeight.w600,
                            ),
                          ),

                          SizedBox(height: 12.h),

                          _buildBillingAddress(),

                          SizedBox(height: 110.h),
                        ],
                      ),
                    ),
                  ),
                ),

                _buildBottomButton(
                  loading,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader(
      BuildContext context,
      ) {
    return SizedBox(
      height: 62.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(
                left: 20.w,
              ),
              child: GestureDetector(
                behavior:
                HitTestBehavior.opaque,
                onTap: () {
                  context.pop();
                },
                child: SizedBox(
                  width: 36.w,
                  height: 36.w,
                  child: Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 24.w,
                  ),
                ),
              ),
            ),
          ),

          Text(
            isEditMode
                ? 'Edit bank card'
                : 'Bank new card',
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

  // =========================================================
  // NAME
  // =========================================================

  Widget _buildNameField() {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        _buildLabel(
          'Name*',
        ),

        SizedBox(height: 12.h),

        _buildTextField(
          controller: _nameController,
          hintText:
          'Enter card holder name here',
          textInputAction:
          TextInputAction.next,
          validator: (value) {
            if (value == null ||
                value.trim().isEmpty) {
              return 'Please enter card holder name';
            }

            return null;
          },
        ),
      ],
    );
  }

  // =========================================================
  // CARD INFORMATION
  // =========================================================

  Widget _buildCardInformation() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xff101010),
        borderRadius:
        BorderRadius.circular(10.r),
        border: Border.all(
          color: const Color(0xff292929),
        ),
      ),
      child: Column(
        children: [
          // CARD NUMBER
          SizedBox(
            height: 62.h,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 18.w,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller:
                      _cardNumberController,
                      keyboardType:
                      TextInputType.number,
                      textInputAction:
                      TextInputAction.next,
                      inputFormatters: [
                        FilteringTextInputFormatter
                            .digitsOnly,
                        LengthLimitingTextInputFormatter(
                          19,
                        ),
                        _CardNumberFormatter(),
                      ],
                      style:
                      AppTypography.bodyMedium
                          .copyWith(
                        color: Colors.white,
                        fontSize: 15.sp,
                      ),
                      decoration:
                      _inputDecoration(
                        hintText: 'Card number',
                      ),
                      validator: (value) {
                        final card =
                            value?.replaceAll(
                              ' ',
                              '',
                            ) ??
                                '';

                        if (card.isEmpty) {
                          return 'Enter card number';
                        }

                        if (card.length < 13) {
                          return 'Enter a valid card number';
                        }

                        return null;
                      },
                    ),
                  ),

                  SizedBox(width: 8.w),

                  _buildCardBrands(),
                ],
              ),
            ),
          ),

          Container(
            height: 1,
            color: const Color(0xff292929),
          ),

          // EXPIRY + CVC
          SizedBox(
            height: 62.h,
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding:
                    EdgeInsets.only(
                      left: 18.w,
                    ),
                    child: TextFormField(
                      controller:
                      _expiryController,
                      keyboardType:
                      TextInputType.number,
                      textInputAction:
                      TextInputAction.next,
                      inputFormatters: [
                        FilteringTextInputFormatter
                            .digitsOnly,
                        LengthLimitingTextInputFormatter(
                          4,
                        ),
                        _ExpiryFormatter(),
                      ],
                      style:
                      AppTypography.bodyMedium
                          .copyWith(
                        color: Colors.white,
                        fontSize: 15.sp,
                      ),
                      decoration:
                      _inputDecoration(
                        hintText: 'MM/YY',
                        border: InputBorder.none,
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.length != 5) {
                          return 'Invalid';
                        }

                        return null;
                      },
                    ),
                  ),
                ),

                Container(
                  width: 1,
                  height: double.infinity,
                  color:
                  const Color(0xff292929),
                ),

                Expanded(
                  child: Padding(
                    padding:
                    EdgeInsets.only(
                      left: 18.w,
                      right: 12.w,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller:
                            _cvcController,
                            keyboardType:
                            TextInputType.number,
                            obscureText: true,
                            textInputAction:
                            TextInputAction.done,
                            inputFormatters: [
                              FilteringTextInputFormatter
                                  .digitsOnly,
                              LengthLimitingTextInputFormatter(
                                4,
                              ),
                            ],
                            style:
                            AppTypography
                                .bodyMedium
                                .copyWith(
                              color:
                              Colors.white,
                              fontSize: 15.sp,
                            ),
                            decoration:
                            _inputDecoration(
                              hintText: 'CVC',
                              border:
                              InputBorder.none,
                            ),
                            validator: (value) {
                              if (value == null ||
                                  value.length <
                                      3) {
                                return 'Invalid';
                              }

                              return null;
                            },
                          ),
                        ),

                        Icon(
                          Icons.credit_card,
                          color:
                          Colors.white70,
                          size: 22.w,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // CARD BRAND ICONS
  // =========================================================

  Widget _buildCardBrands() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _brandBox(
          'VISA',
        ),
        SizedBox(width: 3.w),
        _brandBox(
          '●●',
        ),
        SizedBox(width: 3.w),
        _brandBox(
          'AMEX',
        ),
        SizedBox(width: 3.w),
        _brandBox(
          'DISC',
        ),
      ],
    );
  }

  Widget _brandBox(
      String text,
      ) {
    return Container(
      height: 18.h,
      padding:
      EdgeInsets.symmetric(
        horizontal: 3.w,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(2.r),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(
          color: Colors.black,
          fontSize: 6.sp,
          fontWeight:
          FontWeight.w800,
        ),
      ),
    );
  }

  // =========================================================
  // BILLING ADDRESS
  // =========================================================

  Widget _buildBillingAddress() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xff101010),
        borderRadius:
        BorderRadius.circular(10.r),
        border: Border.all(
          color: const Color(0xff292929),
        ),
      ),
      child: Column(
        children: [
          // COUNTRY
          GestureDetector(
            onTap: _showCountryPicker,
            child: SizedBox(
              height: 62.h,
              child: Padding(
                padding:
                EdgeInsets.symmetric(
                  horizontal: 18.w,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _country,
                        style:
                        AppTypography
                            .bodyMedium
                            .copyWith(
                          color:
                          Colors.white,
                          fontSize: 15.sp,
                        ),
                      ),
                    ),

                    Icon(
                      Icons
                          .keyboard_arrow_down,
                      color:
                      Colors.white60,
                      size: 24.w,
                    ),
                  ],
                ),
              ),
            ),
          ),

          Container(
            height: 1,
            color: const Color(0xff292929),
          ),

          // ZIP
          SizedBox(
            height: 62.h,
            child: Padding(
              padding:
              EdgeInsets.symmetric(
                horizontal: 18.w,
              ),
              child: TextFormField(
                controller:
                _zipController,
                keyboardType:
                TextInputType.number,
                textInputAction:
                TextInputAction.done,
                inputFormatters: [
                  FilteringTextInputFormatter
                      .digitsOnly,
                  LengthLimitingTextInputFormatter(
                    10,
                  ),
                ],
                style:
                AppTypography.bodyMedium
                    .copyWith(
                  color: Colors.white,
                  fontSize: 15.sp,
                ),
                decoration:
                _inputDecoration(
                  hintText: 'ZIP',
                  border:
                  InputBorder.none,
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Enter ZIP';
                  }

                  return null;
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // LABEL
  // =========================================================

  Widget _buildLabel(
      String text,
      ) {
    return Text(
      text,
      style:
      AppTypography.bodyMedium.copyWith(
        color: Colors.white,
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  // =========================================================
  // NORMAL TEXT FIELD
  // =========================================================

  Widget _buildTextField({
    required TextEditingController
    controller,
    required String hintText,
    TextInputAction? textInputAction,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      textInputAction:
      textInputAction,
      style:
      AppTypography.bodyMedium.copyWith(
        color: Colors.white,
        fontSize: 15.sp,
      ),
      decoration:
      _inputDecoration(
        hintText: hintText,
      ),
      validator: validator,
    );
  }

  // =========================================================
  // INPUT DECORATION
  // =========================================================

  InputDecoration _inputDecoration({
    required String hintText,
    InputBorder? border,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle:
      AppTypography.bodyMedium.copyWith(
        color: Colors.white54,
        fontSize: 15.sp,
      ),
      filled: true,
      fillColor: const Color(0xff101010),
      border: border ??
          OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(14.r),
            borderSide: const BorderSide(
              color: Color(0xff292929),
            ),
          ),
      enabledBorder: border ??
          OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(14.r),
            borderSide: const BorderSide(
              color: Color(0xff292929),
            ),
          ),
      focusedBorder: border ??
          OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(14.r),
            borderSide: const BorderSide(
              color: Color(0xff454545),
            ),
          ),
      errorBorder: border ??
          OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(14.r),
            borderSide: const BorderSide(
              color: Color(0xffFF3B30),
            ),
          ),
      focusedErrorBorder: border ??
          OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(14.r),
            borderSide: const BorderSide(
              color: Color(0xffFF3B30),
            ),
          ),
      contentPadding:
      EdgeInsets.symmetric(
        horizontal: 18.w,
        vertical: 15.h,
      ),
    );
  }

  // =========================================================
  // BOTTOM BUTTON
  // =========================================================

  Widget _buildBottomButton(
      bool loading,
      ) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20.w,
        10.h,
        20.w,
        12.h,
      ),
      child: SizedBox(
        width: double.infinity,
        height: 56.h,
        child: ElevatedButton(
          onPressed: loading
              ? null
              : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor:
            const Color(0xffFF1D73),
            disabledBackgroundColor:
            const Color(0xffFF1D73)
                .withValues(alpha: 0.55),
            elevation: 0,
            shape:
            RoundedRectangleBorder(
              borderRadius:
              BorderRadius.circular(
                14.r,
              ),
            ),
          ),
          child: loading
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
            isEditMode
                ? 'Update'
                : 'Add',
            style:
            AppTypography.bodyMedium
                .copyWith(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight:
              FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // COUNTRY PICKER
  // =========================================================

  void _showCountryPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black,
      shape: RoundedRectangleBorder(
        borderRadius:
        BorderRadius.vertical(
          top: Radius.circular(24.r),
        ),
      ),
      builder: (sheetContext) {
        const countries = [
          'United States',
          'Canada',
          'United Kingdom',
          'India',
          'Australia',
          'United Arab Emirates',
        ];

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20.w,
              20.h,
              20.w,
              20.h,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Select country',
                  style:
                  AppTypography.bodyMedium
                      .copyWith(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight:
                    FontWeight.w700,
                  ),
                ),

                SizedBox(height: 14.h),

                ...countries.map(
                      (country) {
                    return ListTile(
                      contentPadding:
                      EdgeInsets.zero,
                      title: Text(
                        country,
                        style:
                        AppTypography
                            .bodyMedium
                            .copyWith(
                          color:
                          Colors.white,
                          fontSize: 15.sp,
                        ),
                      ),
                      trailing:
                      country == _country
                          ? const Icon(
                        Icons.check,
                        color:
                        Color(
                          0xffFF1D73,
                        ),
                      )
                          : null,
                      onTap: () {
                        setState(() {
                          _country =
                              country;
                        });

                        Navigator.of(
                          sheetContext,
                        ).pop();
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // =========================================================
  // SUBMIT
  // =========================================================

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!
        .validate()) {
      return;
    }

    final controller =
    context.read<WalletController>();

    final String cardNumber =
    _cardNumberController.text
        .replaceAll(
      ' ',
      '',
    )
        .trim();

    // =======================================================
    // ADD
    // =======================================================

    if (!isEditMode) {
      final bool success =
      await controller.addLinkedAccount(
        method: _method,
        accountHolderName:
        _nameController.text.trim(),
        cardNumber: cardNumber,
      );

      if (!mounted) return;

      if (success) {
        context.pop(true);
      } else {
        _showError(
          'Unable to add bank card.',
        );
      }

      return;
    }

    // =======================================================
    // UPDATE
    // =======================================================

    final bool success =
    await controller.updateLinkedAccount(
      id: widget.account!.id,
      accountHolderName:
      _nameController.text.trim(),
      bankName:
      widget.account!.bankName ?? '',
      method: _method,
    );

    if (!mounted) return;

    if (success) {
      context.pop(true);
    } else {
      _showError(
        'Unable to update bank card.',
      );
    }
  }

  // =========================================================
  // ERROR
  // =========================================================

  void _showError(
      String message,
      ) {
    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
        const Color(0xffD32F2F),
      ),
    );
  }
}

// ===========================================================
// CARD NUMBER FORMATTER
// ===========================================================

class _CardNumberFormatter
    extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final digits =
    newValue.text.replaceAll(
      ' ',
      '',
    );

    final buffer = StringBuffer();

    for (int i = 0;
    i < digits.length;
    i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }

      buffer.write(digits[i]);
    }

    final formatted =
    buffer.toString();

    return TextEditingValue(
      text: formatted,
      selection:
      TextSelection.collapsed(
        offset: formatted.length,
      ),
    );
  }
}

// ===========================================================
// EXPIRY FORMATTER
// ===========================================================

class _ExpiryFormatter
    extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final digits =
    newValue.text.replaceAll(
      '/',
      '',
    );

    String formatted = digits;

    if (digits.length > 2) {
      formatted =
      '${digits.substring(0, 2)}/'
          '${digits.substring(2)}';
    }

    if (formatted.length > 5) {
      formatted =
          formatted.substring(0, 5);
    }

    return TextEditingValue(
      text: formatted,
      selection:
      TextSelection.collapsed(
        offset: formatted.length,
      ),
    );
  }
}