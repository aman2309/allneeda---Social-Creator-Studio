import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/wallet/controller/wallet_controller.dart';

import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:provider/provider.dart';

class AddBankAccountPage extends StatefulWidget {
  final dynamic account;
  const AddBankAccountPage({
    super.key,
    this.account,
  });

  bool get isEditMode => account != null;
  @override
  State<AddBankAccountPage> createState() =>
      _AddBankAccountPageState();
}

class _AddBankAccountPageState
    extends State<AddBankAccountPage> {

  bool get _isEditMode => widget.account != null;

  // =========================================================
  // CONTROLLERS
  // =========================================================

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController =
  TextEditingController();

  final TextEditingController _accountNumberController =
  TextEditingController();

  final TextEditingController _routingNumberController =
  TextEditingController();

  final TextEditingController _addressController =
  TextEditingController();

  // =========================================================
  // STATE
  // =========================================================

  String? _selectedBank;

  bool _isAdding = false;

  // =========================================================
  // BANK LIST
  // =========================================================

  final List<String> _banks = const [
    'Bank of America',
    'Chase Bank',
    'Wells Fargo',
    'Citibank',
    'U.S. Bank',
    'PNC Bank',
    'Capital One',
    'TD Bank',
    'Truist Bank',
    'Other',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _accountNumberController.dispose();
    _routingNumberController.dispose();
    _addressController.dispose();

    super.dispose();
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  void initState() {
    super.initState();

    if (widget.account != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _prefillAccount();
      });
    }
  }

  void _prefillAccount() {
    final account = widget.account;

    _nameController.text =
        account.accountHolderName?.toString() ?? '';

    final bankName =
    account.bankName?.toString();

    if (bankName != null &&
        bankName.isNotEmpty &&
        _banks.contains(bankName)) {
      _selectedBank = bankName;
    }

    // IMPORTANT:
    // Account number, routing number and address
    // are intentionally NOT populated/edited.
    //
    // Update API accepts only:
    // accountHolderName
    // bankName

    if (mounted) {
      setState(() {});
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      resizeToAvoidBottomInset: true,

      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  physics:
                  const BouncingScrollPhysics(),

                  padding: EdgeInsets.fromLTRB(
                    15.w,
                    5.h,
                    15.w,
                    120.h,
                  ),

                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      _buildLabel(
                        'Name',
                        required: true,
                      ),

                      SizedBox(height: 8.h),

                      _buildTextField(
                        controller:
                        _nameController,
                        hintText:
                        'Enter account holder name here',
                        keyboardType:
                        TextInputType.name,
                        textCapitalization:
                        TextCapitalization.words,
                        textInputAction:
                        TextInputAction.next,
                        validator:
                        _validateName,
                      ),

                      SizedBox(height: 10.h),

                      _buildLabel(
                        'Bank',
                        required: true,
                      ),

                      SizedBox(height: 8.h),

                      _buildBankDropdown(),

                      SizedBox(height: 10.h),

                      _buildLabel(
                        'Account number',
                        required: true,
                      ),

                      SizedBox(height: 8.h),

                      // _buildTextField(
                      //   controller:
                      //   _accountNumberController,
                      //   hintText:
                      //   'e.g. 7632 8324 8327 8322',
                      //   keyboardType:
                      //   TextInputType.number,
                      //   textInputAction:
                      //   TextInputAction.next,
                      //   inputFormatters: [
                      //     FilteringTextInputFormatter
                      //         .digitsOnly,
                      //   ],
                      //   validator:
                      //   _validateAccountNumber,
                      // ),
                      _buildTextField(
                        controller: _accountNumberController,
                        hintText: 'e.g. 7632 8324 8327 8322',
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: _isEditMode
                            ? null
                            : _validateAccountNumber,
                        readOnly: _isEditMode,
                      ),

                      SizedBox(height: 10.h),

                      _buildLabel(
                        'Routing number',
                        required: true,
                      ),

                      SizedBox(height: 8.h),

                      // _buildTextField(
                      //   controller:
                      //   _routingNumberController,
                      //   hintText:
                      //   'e.g. 76324543',
                      //   keyboardType:
                      //   TextInputType.number,
                      //   textInputAction:
                      //   TextInputAction.next,
                      //   inputFormatters: [
                      //     FilteringTextInputFormatter
                      //         .digitsOnly,
                      //   ],
                      //   maxLength: 9,
                      //   validator:
                      //   _validateRoutingNumber,
                      // ),
                      _buildTextField(
                        controller: _routingNumberController,
                        hintText: 'e.g. 76324543',
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        maxLength: 9,
                        validator: _isEditMode
                            ? null
                            : _validateRoutingNumber,
                        readOnly: _isEditMode,
                      ),

                      SizedBox(height: 10.h),

                      _buildLabel(
                        'Address',
                        required: false,
                      ),

                      SizedBox(height: 8.h),

                      // _buildTextField(
                      //   controller:
                      //   _addressController,
                      //   hintText:
                      //   'Enter your bank address',
                      //   keyboardType:
                      //   TextInputType.streetAddress,
                      //   textCapitalization:
                      //   TextCapitalization.sentences,
                      //   textInputAction:
                      //   TextInputAction.done,
                      //   maxLines: 1,
                      // ),
                      _buildTextField(
                        controller: _addressController,
                        hintText: 'Enter your bank address',
                        keyboardType:
                        TextInputType.streetAddress,
                        textCapitalization:
                        TextCapitalization.sentences,
                        textInputAction:
                        TextInputAction.done,
                        maxLines: 1,
                        readOnly: _isEditMode,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar:
      _buildBottomButton(),
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _buildHeader() {
    return SizedBox(
      height: 62.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(
                left: 13.w,
              ),
              child: GestureDetector(
                behavior:
                HitTestBehavior.opaque,
                onTap: () {
                  if (_isAdding) return;

                  context.pop();
                },
                child: SizedBox(
                  width: 36.w,
                  height: 36.w,
                  child: Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 23.w,
                  ),
                ),
              ),
            ),
          ),

          Text(
            _isEditMode
                ? 'Edit bank account'
                : 'Add new bank account',
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontSize: 17.sp,
              fontWeight: FontWeight.w700,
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
      String title, {
        required bool required,
      }) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: title,
          ),
          if (required)
            const TextSpan(
              text: ' *',
            ),
        ],
      ),
      style:
      AppTypography.bodyMedium.copyWith(
        color: Colors.white,
        fontSize: 12.5.sp,
        fontWeight: FontWeight.w600,
        height: 1.1,
      ),
    );
  }

  // =========================================================
  // TEXT FIELD
  // =========================================================

  // Widget _buildTextField({
  //   required TextEditingController controller,
  //   required String hintText,
  //   required TextInputType keyboardType,
  //   TextInputAction? textInputAction,
  //   TextCapitalization textCapitalization =
  //       TextCapitalization.none,
  //   List<TextInputFormatter>? inputFormatters,
  //   String? Function(String?)? validator,
  //   int? maxLength,
  //   int maxLines = 1,
  // }) {
  //   return SizedBox(
  //     height: maxLines == 1 ? 50.h : null,
  //     child: TextFormField(
  //       controller: controller,
  //       keyboardType: keyboardType,
  //       textInputAction: textInputAction,
  //       textCapitalization:
  //       textCapitalization,
  //
  //       inputFormatters:
  //       inputFormatters,
  //
  //       validator: validator,
  //
  //       maxLength: maxLength,
  //
  //       maxLines: maxLines,
  //
  //       style:
  //       AppTypography.bodyMedium.copyWith(
  //         color: Colors.white,
  //         fontSize: 12.5.sp,
  //         fontWeight: FontWeight.w400,
  //       ),
  //
  //       cursorColor:
  //       const Color(0xffFF1D73),
  //
  //       cursorWidth: 1.2,
  //
  //       autovalidateMode:
  //       AutovalidateMode.onUserInteraction,
  //
  //       decoration: InputDecoration(
  //         hintText: hintText,
  //
  //         hintStyle:
  //         AppTypography.bodyMedium.copyWith(
  //           color: const Color(0xff777777),
  //           fontSize: 12.5.sp,
  //           fontWeight: FontWeight.w400,
  //         ),
  //
  //         filled: true,
  //
  //         fillColor:
  //         const Color(0xff111111),
  //
  //         contentPadding:
  //         EdgeInsets.symmetric(
  //           horizontal: 14.w,
  //           vertical: 14,
  //         ),
  //
  //         counterText: '',
  //
  //         isDense: true,
  //
  //         border: OutlineInputBorder(
  //           borderRadius:
  //           BorderRadius.circular(10.r),
  //           borderSide: const BorderSide(
  //             color: Color(0xff292929),
  //             width: 1,
  //           ),
  //         ),
  //
  //         enabledBorder:
  //         OutlineInputBorder(
  //           borderRadius:
  //           BorderRadius.circular(10.r),
  //           borderSide: const BorderSide(
  //             color: Color(0xff292929),
  //             width: 1,
  //           ),
  //         ),
  //
  //         focusedBorder:
  //         OutlineInputBorder(
  //           borderRadius:
  //           BorderRadius.circular(10.r),
  //           borderSide: const BorderSide(
  //             color: Color(0xff3A3A3A),
  //             width: 1,
  //           ),
  //         ),
  //
  //         errorBorder:
  //         OutlineInputBorder(
  //           borderRadius:
  //           BorderRadius.circular(10.r),
  //           borderSide: const BorderSide(
  //             color: Color(0xffFF3B30),
  //             width: 1,
  //           ),
  //         ),
  //
  //         focusedErrorBorder:
  //         OutlineInputBorder(
  //           borderRadius:
  //           BorderRadius.circular(10.r),
  //           borderSide: const BorderSide(
  //             color: Color(0xffFF3B30),
  //             width: 1,
  //           ),
  //         ),
  //
  //         errorStyle:
  //         AppTypography.bodyMedium.copyWith(
  //           color: const Color(0xffFF453A),
  //           fontSize: 9.5.sp,
  //           height: 1.1,
  //         ),
  //       ),
  //     ),
  //   );
  // }
  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required TextInputType keyboardType,
    TextInputAction? textInputAction,
    TextCapitalization textCapitalization =
        TextCapitalization.none,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    int? maxLength,
    int maxLines = 1,
    bool readOnly = false,
  }) {
    return SizedBox(
      height: maxLines == 1 ? 50.h : null,
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        textCapitalization: textCapitalization,
        inputFormatters: inputFormatters,
        validator: validator,
        maxLength: maxLength,
        maxLines: maxLines,
        readOnly: readOnly,

        style: AppTypography.bodyMedium.copyWith(
          color: readOnly
              ? const Color(0xff777777)
              : Colors.white,
          fontSize: 12.5.sp,
          fontWeight: FontWeight.w400,
        ),

        cursorColor:
        const Color(0xffFF1D73),

        cursorWidth: 1.2,

        autovalidateMode:
        AutovalidateMode.onUserInteraction,

        decoration: InputDecoration(
          hintText: hintText,

          hintStyle:
          AppTypography.bodyMedium.copyWith(
            color: const Color(0xff777777),
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w400,
          ),

          filled: true,

          fillColor:
          const Color(0xff111111),

          contentPadding:
          EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 14,
          ),

          counterText: '',

          isDense: true,

          border: OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(10.r),
            borderSide: const BorderSide(
              color: Color(0xff292929),
              width: 1,
            ),
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(10.r),
            borderSide: const BorderSide(
              color: Color(0xff292929),
              width: 1,
            ),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(10.r),
            borderSide: const BorderSide(
              color: Color(0xff3A3A3A),
              width: 1,
            ),
          ),

          errorBorder: OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(10.r),
            borderSide: const BorderSide(
              color: Color(0xffFF3B30),
              width: 1,
            ),
          ),

          focusedErrorBorder: OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(10.r),
            borderSide: const BorderSide(
              color: Color(0xffFF3B30),
              width: 1,
            ),
          ),

          errorStyle:
          AppTypography.bodyMedium.copyWith(
            color: const Color(0xffFF453A),
            fontSize: 9.5.sp,
            height: 1.1,
          ),
        ),
      ),
    );
  }

  // =========================================================
  // BANK DROPDOWN
  // =========================================================

  Widget _buildBankDropdown() {
    return SizedBox(
      height: 45.h,
      child: DropdownButtonFormField<String>(
        value: _selectedBank,

        isExpanded: true,

        icon: Icon(
          Icons.keyboard_arrow_down,
          color: Colors.white,
          size: 21.w,
        ),

        dropdownColor:
        const Color(0xff181818),

        style:
        AppTypography.bodyMedium.copyWith(
          color: Colors.white,
          fontSize: 12.5.sp,
          fontWeight: FontWeight.w400,
        ),

        decoration: InputDecoration(
          hintText: '- select bank -',

          hintStyle:
          AppTypography.bodyMedium.copyWith(
            color: const Color(0xff777777),
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w400,
          ),

          filled: true,

          fillColor:
          const Color(0xff111111),

          contentPadding:
          EdgeInsets.symmetric(
            horizontal: 14.w,
            vertical: 14,
          ),

          isDense: true,

          border: OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(10.r),
            borderSide: const BorderSide(
              color: Color(0xff292929),
            ),
          ),

          enabledBorder:
          OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(10.r),
            borderSide: const BorderSide(
              color: Color(0xff292929),
            ),
          ),

          focusedBorder:
          OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(10.r),
            borderSide: const BorderSide(
              color: Color(0xff3A3A3A),
            ),
          ),

          errorBorder:
          OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(10.r),
            borderSide: const BorderSide(
              color: Color(0xffFF3B30),
            ),
          ),

          focusedErrorBorder:
          OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(10.r),
            borderSide: const BorderSide(
              color: Color(0xffFF3B30),
            ),
          ),

          errorStyle:
          AppTypography.bodyMedium.copyWith(
            color: const Color(0xffFF453A),
            fontSize: 9.5.sp,
          ),
        ),

        items: _banks.map(
              (bank) {
            return DropdownMenuItem<String>(
              value: bank,
              child: Text(
                bank,
                maxLines: 1,
                overflow:
                TextOverflow.ellipsis,
              ),
            );
          },
        ).toList(),

        onChanged: _isAdding
            ? null
            : (value) {
          setState(() {
            _selectedBank = value;
          });
        },

        validator: (value) {
          if (value == null ||
              value.trim().isEmpty) {
            return 'Please select a bank';
          }

          return null;
        },
      ),
    );
  }

  // =========================================================
  // BOTTOM ADD BUTTON
  // =========================================================

  Widget _buildBottomButton() {
    return SafeArea(
      top: false,
      child: Container(
        color: Colors.black,
        padding: EdgeInsets.fromLTRB(
          15.w,
          10.h,
          15.w,
          15.h,
        ),
        child: SizedBox(
          height: 39.h,
          width: double.infinity,
          child: ElevatedButton(
            onPressed:
            _isAdding ? null : _handleAdd,
            style: ElevatedButton.styleFrom(
              backgroundColor:
              const Color(0xffFF1D73),

              disabledBackgroundColor:
              const Color(0xffFF1D73)
                  .withOpacity(0.65),

              foregroundColor:
              Colors.white,

              elevation: 0,

              shadowColor:
              Colors.transparent,

              shape:
              RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(
                  10.r,
                ),
              ),

              padding: EdgeInsets.zero,
            ),
            child: _isAdding
                ? SizedBox(
              width: 19.w,
              height: 19.w,
              child:
              const CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : Text(
              _isEditMode ? 'Update' : 'Add',
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white,
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // VALIDATION
  // =========================================================

  String? _validateName(
      String? value,
      ) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Account holder name is required';
    }

    if (name.length < 2) {
      return 'Enter a valid name';
    }

    return null;
  }

  String? _validateAccountNumber(
      String? value,
      ) {
    final accountNumber =
        value?.trim() ?? '';

    if (accountNumber.isEmpty) {
      return 'Account number is required';
    }

    if (accountNumber.length < 4) {
      return 'Enter a valid account number';
    }

    return null;
  }

  String? _validateRoutingNumber(
      String? value,
      ) {
    final routingNumber =
        value?.trim() ?? '';

    if (routingNumber.isEmpty) {
      return 'Routing number is required';
    }

    if (routingNumber.length < 8) {
      return 'Enter a valid routing number';
    }

    return null;
  }

  // =========================================================
  // ADD
  // =========================================================

  // Future<void> _handleAdd() async {
  //   FocusScope.of(context).unfocus();
  //
  //   // ---------------------------------------------------------
  //   // Validate form
  //   // ---------------------------------------------------------
  //   if (!_formKey.currentState!.validate()) {
  //     return;
  //   }
  //
  //   // ---------------------------------------------------------
  //   // Validate bank selection
  //   // ---------------------------------------------------------
  //   if (_selectedBank == null ||
  //       _selectedBank!.trim().isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text(
  //           'Please select a bank',
  //         ),
  //       ),
  //     );
  //     return;
  //   }
  //
  //   // Prevent multiple API calls
  //   if (_isAdding) {
  //     return;
  //   }
  //
  //   // ---------------------------------------------------------
  //   // Get values
  //   // ---------------------------------------------------------
  //   final name =
  //   _nameController.text.trim();
  //
  //   final bank =
  //   _selectedBank!.trim();
  //
  //   final accountNumber =
  //   _accountNumberController.text.trim();
  //
  //   final routingNumber =
  //   _routingNumberController.text.trim();
  //
  //   final address =
  //   _addressController.text.trim();
  //
  //   // ---------------------------------------------------------
  //   // Additional validation
  //   // ---------------------------------------------------------
  //   if (name.isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text(
  //           'Please enter account holder name',
  //         ),
  //       ),
  //     );
  //     return;
  //   }
  //
  //   if (accountNumber.isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text(
  //           'Please enter account number',
  //         ),
  //       ),
  //     );
  //     return;
  //   }
  //
  //   if (routingNumber.isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text(
  //           'Please enter routing number',
  //         ),
  //       ),
  //     );
  //     return;
  //   }
  //
  //   // ---------------------------------------------------------
  //   // Start loading
  //   // ---------------------------------------------------------
  //   setState(() {
  //     _isAdding = true;
  //   });
  //
  //   try {
  //     debugPrint(
  //       '========================================',
  //     );
  //     debugPrint(
  //       'ADDING BANK ACCOUNT',
  //     );
  //     debugPrint(
  //       '========================================',
  //     );
  //
  //     debugPrint(
  //       'Account Holder: $name',
  //     );
  //
  //     debugPrint(
  //       'Bank: $bank',
  //     );
  //
  //     // Don't print sensitive banking information
  //     debugPrint(
  //       'Account Number: ****${accountNumber.length >= 4 ? accountNumber.substring(accountNumber.length - 4) : accountNumber}',
  //     );
  //
  //     debugPrint(
  //       'Routing Number: ${routingNumber.isNotEmpty ? "********" : ""}',
  //     );
  //
  //     // ---------------------------------------------------------
  //     // Call existing WalletController API
  //     // ---------------------------------------------------------
  //     final controller =
  //     context.read<WalletController>();
  //
  //     final success =
  //     await controller.addLinkedAccount(
  //       method: 'bank_transfer',
  //       accountHolderName: name,
  //       bankName: bank,
  //       accountNumber: accountNumber,
  //       routingNumber: routingNumber,
  //       address: address.isEmpty
  //           ? null
  //           : address,
  //     );
  //
  //     // ---------------------------------------------------------
  //     // Check widget still mounted
  //     // ---------------------------------------------------------
  //     if (!mounted) {
  //       return;
  //     }
  //
  //     // ---------------------------------------------------------
  //     // API SUCCESS
  //     // ---------------------------------------------------------
  //     if (success) {
  //       setState(() {
  //         _isAdding = false;
  //       });
  //
  //
  //       // Return to previous page.
  //       //
  //       // true tells the previous page that a new
  //       // account was successfully added.
  //       context.pop(true);
  //
  //       return;
  //     }
  //
  //     // ---------------------------------------------------------
  //     // API FAILED
  //     // ---------------------------------------------------------
  //     setState(() {
  //       _isAdding = false;
  //     });
  //
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text(
  //           'Unable to add bank account. Please try again.',
  //         ),
  //         backgroundColor:
  //         Color(0xffD32F2F),
  //       ),
  //     );
  //   } catch (e) {
  //     debugPrint(
  //       'Add Bank Account Error: $e',
  //     );
  //
  //     if (!mounted) {
  //       return;
  //     }
  //
  //     setState(() {
  //       _isAdding = false;
  //     });
  //
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text(
  //           'Unable to add bank account: $e',
  //         ),
  //         backgroundColor:
  //         const Color(0xffD32F2F),
  //       ),
  //     );
  //   }
  // }

  Future<void> _handleAdd() async {
    FocusScope.of(context).unfocus();

    if (_isAdding) {
      return;
    }

    // =========================================================
    // EDIT MODE
    // =========================================================
    if (_isEditMode) {
      if (!_formKey.currentState!.validate()) {
        return;
      }

      if (_selectedBank == null ||
          _selectedBank!.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please select a bank',
            ),
          ),
        );
        return;
      }

      final name =
      _nameController.text.trim();

      final bank =
      _selectedBank!.trim();

      if (name.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Account holder name is required',
            ),
          ),
        );
        return;
      }

      setState(() {
        _isAdding = true;
      });

      try {
        final controller =
        context.read<WalletController>();

        final int accountId =
        int.parse(
          widget.account.id.toString(),
        );

        debugPrint(
          '================================',
        );
        debugPrint(
          'UPDATE BANK ACCOUNT',
        );
        debugPrint(
          'ID: $accountId',
        );
        debugPrint(
          'Account Holder: $name',
        );
        debugPrint(
          'Bank: $bank',
        );
        debugPrint(
          '================================',
        );

        final success =
        await controller.updateLinkedAccount(
          id: accountId,
          accountHolderName: name,
          bankName: bank,
          method: 'bank_transfer',
        );

        if (!mounted) {
          return;
        }

        setState(() {
          _isAdding = false;
        });

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Bank account updated successfully.',
              ),
            ),
          );

          context.pop(true);
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Unable to update bank account.',
            ),
            backgroundColor:
            Color(0xffD32F2F),
          ),
        );
      } catch (e) {
        debugPrint(
          'Update Bank Account Error: $e',
        );

        if (!mounted) {
          return;
        }

        setState(() {
          _isAdding = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Unable to update bank account: $e',
            ),
            backgroundColor:
            const Color(0xffD32F2F),
          ),
        );
      }

      return;
    }

    // =========================================================
    // ADD MODE
    // =========================================================

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedBank == null ||
        _selectedBank!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select a bank',
          ),
        ),
      );
      return;
    }

    final name =
    _nameController.text.trim();

    final bank =
    _selectedBank!.trim();

    final accountNumber =
    _accountNumberController.text.trim();

    final routingNumber =
    _routingNumberController.text.trim();

    final address =
    _addressController.text.trim();

    setState(() {
      _isAdding = true;
    });

    try {
      final controller =
      context.read<WalletController>();

      final success =
      await controller.addLinkedAccount(
        method: 'bank_transfer',
        accountHolderName: name,
        bankName: bank,
        accountNumber: accountNumber,
        routingNumber: routingNumber,
        address: address.isEmpty
            ? null
            : address,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isAdding = false;
      });

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Bank account added successfully.',
            ),
          ),
        );

        context.pop(true);
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to add bank account.',
          ),
          backgroundColor:
          Color(0xffD32F2F),
        ),
      );
    } catch (e) {
      debugPrint(
        'Add Bank Account Error: $e',
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isAdding = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to add bank account: $e',
          ),
          backgroundColor:
          const Color(0xffD32F2F),
        ),
      );
    }
  }
}