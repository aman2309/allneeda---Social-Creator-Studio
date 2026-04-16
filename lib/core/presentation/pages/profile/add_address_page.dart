import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/validators.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/core/widgets/services_app_bar.dart';
import 'package:mr_amani_customer_app/features/user_addresses/domain/entities/user_address.dart';
import 'package:mr_amani_customer_app/features/user_addresses/presentation/providers/user_addresses_provider.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

class AddAddressPage extends StatefulWidget {
  const AddAddressPage({super.key, this.address});

  final UserAddress? address;

  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  late final TextEditingController _nicknameController;
  late final TextEditingController _addressTypeController;
  late final TextEditingController _fullAddressController;
  late final TextEditingController _googleAddressController;
  late final TextEditingController _latitudeController;
  late final TextEditingController _longitudeController;
  bool _makeDefault = false;
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.address != null;

    _nicknameController = TextEditingController(
      text: widget.address?.nickName ?? '',
    );
    _addressTypeController = TextEditingController(
      text: widget.address?.addressType ?? '',
    );
    _fullAddressController = TextEditingController(
      text: widget.address?.address ?? '',
    );
    _googleAddressController = TextEditingController(
      text: widget.address?.googleAddress ?? '',
    );
    _latitudeController = TextEditingController();
    _longitudeController = TextEditingController();
    _makeDefault = widget.address?.setDefault ?? false;
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _addressTypeController.dispose();
    _fullAddressController.dispose();
    _googleAddressController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  Future<void> _handleSaveAddress(BuildContext context) async {
    // Validation
    final addressError = Validators.validateRequired(
      _fullAddressController.text.trim(),
      'Address',
    );
    if (addressError != null) {
      AppSnackbar.showError(addressError, context: context);
      return;
    }

    final provider = Provider.of<UserAddressesProvider>(context, listen: false);

    final data = {
      'GoogleAddress': _googleAddressController.text.trim().isEmpty
          ? _fullAddressController.text.trim()
          : _googleAddressController.text.trim(),
      'Address': _fullAddressController.text.trim(),
      'setDefult': _makeDefault,
      'Status': true,
      if (_nicknameController.text.trim().isNotEmpty)
        'nickName': _nicknameController.text.trim(),
      if (_addressTypeController.text.trim().isNotEmpty)
        'addressType': _addressTypeController.text.trim(),
      if (_latitudeController.text.trim().isNotEmpty)
        'latitude': double.tryParse(_latitudeController.text.trim()) ?? 0,
      if (_longitudeController.text.trim().isNotEmpty)
        'longitude': double.tryParse(_longitudeController.text.trim()) ?? 0,
    };

    bool success;
    if (_isEditMode && widget.address != null) {
      success = await provider.updateAddress(
        addressId: widget.address!.userAddressId,
        data: data,
      );
    } else {
      success = await provider.createAddress(data);
    }

    if (!mounted) return;

    if (success) {
      if (!mounted) return;
      await _showSuccessDialog(context);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } else {
      if (!mounted) return;
      AppSnackbar.showError(
        provider.error?.message ??
            'Failed to ${_isEditMode ? 'update' : 'create'} address',
        context: context,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ChangeNotifierProvider(
      create: (_) => di.sl<UserAddressesProvider>(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Consumer<UserAddressesProvider>(
            builder: (context, provider, _) {
              return Stack(
                children: [
                  Column(
                    children: [
                      const ServicesAppBar(useSliver: false),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 12.h,
                        ),
                        child: Row(
                          children: [
                            const _BackButton(),
                            SizedBox(width: 12.w),
                            Text(
                              _isEditMode
                                  ? 'Edit Address'
                                  : l10n.addAddressTitle,
                              style: AppTypography.h2.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.lightBlack,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12.h),
                      _MapPreview(),
                      SizedBox(height: 24.h),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Address Details',
                                style: AppTypography.h2.copyWith(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.lightBlack,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              _LabeledField(
                                label: l10n.addAddressNicknameLabel,
                                child: _InputContainer(
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _nicknameController.text.isEmpty
                                          ? null
                                          : _nicknameController.text,
                                      hint: Text(
                                        l10n.addAddressNicknameHint,
                                        style: AppTypography.bodyMedium
                                            .copyWith(
                                              fontSize: 16.sp,
                                              color: const Color(0xFF938F9C),
                                            ),
                                      ),
                                      borderRadius: BorderRadius.circular(12.r),
                                      icon: Icon(
                                        Icons.expand_more,
                                        color: const Color(0xFF323135),
                                        size: 22.w,
                                      ),
                                      items:
                                          const [
                                            'Home',
                                            'Office',
                                            'Guest House',
                                            'Other',
                                          ].map((label) {
                                            return DropdownMenuItem<String>(
                                              value: label,
                                              child: Text(
                                                label,
                                                style: AppTypography.bodyMedium
                                                    .copyWith(
                                                      fontSize: 16.sp,
                                                      color:
                                                          AppColors.lightBlack,
                                                    ),
                                              ),
                                            );
                                          }).toList(),
                                      onChanged: (value) {
                                        setState(() {
                                          _nicknameController.text =
                                              value ?? '';
                                        });
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              _LabeledField(
                                label: 'Address Type',
                                child: _InputContainer(
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _addressTypeController.text.isEmpty
                                          ? null
                                          : _addressTypeController.text,
                                      hint: Text(
                                        'Select Type',
                                        style: AppTypography.bodyMedium
                                            .copyWith(
                                              fontSize: 16.sp,
                                              color: const Color(0xFF938F9C),
                                            ),
                                      ),
                                      borderRadius: BorderRadius.circular(12.r),
                                      icon: Icon(
                                        Icons.expand_more,
                                        color: const Color(0xFF323135),
                                        size: 22.w,
                                      ),
                                      items:
                                          const [
                                            'Home',
                                            'Office',
                                            'Apartment',
                                            'Other',
                                          ].map((label) {
                                            return DropdownMenuItem<String>(
                                              value: label,
                                              child: Text(
                                                label,
                                                style: AppTypography.bodyMedium
                                                    .copyWith(
                                                      fontSize: 16.sp,
                                                      color:
                                                          AppColors.lightBlack,
                                                    ),
                                              ),
                                            );
                                          }).toList(),
                                      onChanged: (value) {
                                        setState(() {
                                          _addressTypeController.text =
                                              value ?? '';
                                        });
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              _LabeledField(
                                label: l10n.addAddressFullLabel,
                                child: _InputContainer(
                                  child: AppTextField(
                                    controller: _fullAddressController,
                                    hintText: l10n.addAddressFullHint,
                                    fillColor: Colors.transparent,
                                    maxLines: 2,
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              _LabeledField(
                                label: 'Google Address (Optional)',
                                child: _InputContainer(
                                  child: AppTextField(
                                    controller: _googleAddressController,
                                    hintText: 'Enter Google Maps address',
                                    fillColor: Colors.transparent,
                                    maxLines: 2,
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: _LabeledField(
                                      label: 'Latitude (Optional)',
                                      child: _InputContainer(
                                        child: AppTextField(
                                          controller: _latitudeController,
                                          hintText: 'e.g., 28.7041',
                                          fillColor: Colors.transparent,
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: _LabeledField(
                                      label: 'Longitude (Optional)',
                                      child: _InputContainer(
                                        child: AppTextField(
                                          controller: _longitudeController,
                                          hintText: 'e.g., 77.1025',
                                          fillColor: Colors.transparent,
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 16.h),
                              Row(
                                children: [
                                  SizedBox(
                                    width: 20.w,
                                    height: 20.w,
                                    child: Checkbox(
                                      value: _makeDefault,
                                      onChanged: (value) {
                                        setState(
                                          () => _makeDefault = value ?? false,
                                        );
                                      },
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  Expanded(
                                    child: Text(
                                      l10n.addAddressMakeDefault,
                                      style: AppTypography.bodyMedium.copyWith(
                                        fontSize: 16.sp,
                                        color: const Color(0xFF938F9C),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 24.h),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                        ).copyWith(bottom: 24.h),
                        child: SizedBox(
                          width: double.infinity,
                          height: 55.h,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.brandRed.withValues(
                                alpha: 0.8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                            onPressed: () => _handleSaveAddress(context),
                            child: Text(
                              _isEditMode
                                  ? 'Update Address'
                                  : l10n.addAddressConfirm,
                              style: AppTypography.button.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Loading overlay
                  if (provider.isCreating || provider.isUpdating)
                    Container(
                      color: Colors.black.withOpacity(0.5),
                      child: const Center(
                        child: ThemedLoader(),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _showSuccessDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _AddAddressSuccessDialog(isEditMode: _isEditMode),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        width: 36.w,
        height: 36.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Icon(Icons.arrow_back, size: 18.w, color: Colors.black),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.lightBlack,
          ),
        ),
        SizedBox(height: 6.h),
        child,
      ],
    );
  }
}

class _InputContainer extends StatelessWidget {
  const _InputContainer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: 52.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: const Color(0xFFE6E6E6)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      alignment: Alignment.centerLeft,
      child: child,
    );
  }
}

class _AddAddressSuccessDialog extends StatefulWidget {
  const _AddAddressSuccessDialog({this.isEditMode = false});

  final bool isEditMode;

  @override
  State<_AddAddressSuccessDialog> createState() =>
      _AddAddressSuccessDialogState();
}

class _AddAddressSuccessDialogState extends State<_AddAddressSuccessDialog> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78.w,
              height: 78.w,
              decoration: const BoxDecoration(
                color: Color(0xFFE6F5E5),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.check_circle,
                color: const Color(0xFF0C9409),
                size: 48.w,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              widget.isEditMode
                  ? 'Address Updated!'
                  : l10n.addAddressSuccessTitle,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF323135),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              widget.isEditMode
                  ? 'Your address has been updated successfully'
                  : l10n.addAddressSuccessMessage,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF68656E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPreview extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220.h,
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE6E6E6)),
        image: const DecorationImage(
          image: AssetImage('assets/images/misc/add_address_map.png'),
          fit: BoxFit.cover,
        ),
      ),
      alignment: Alignment.center,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: const Color(0xFFEFE9E1),
          borderRadius: BorderRadius.circular(45.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_on, size: 18.w, color: Colors.red),
            SizedBox(width: 4.w),
            Text(
              'Select Location',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
