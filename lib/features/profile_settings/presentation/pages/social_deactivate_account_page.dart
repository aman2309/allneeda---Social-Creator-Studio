import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/country_selection_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';

/// Page for deactivating user account
class SocialDeactivateAccountPage extends StatefulWidget {
  const SocialDeactivateAccountPage({super.key});

  @override
  State<SocialDeactivateAccountPage> createState() =>
      _SocialDeactivateAccountPageState();
}

class _SocialDeactivateAccountPageState
    extends State<SocialDeactivateAccountPage> {
  final TextEditingController _phoneController = TextEditingController();
  String _selectedCountryCode = '+1';
  String _selectedCountry = 'United States';
  String _selectedFlagAsset = 'assets/icons/flag_us.svg';

  bool _showInput = false;

  static const List<String> _defaultInfoBullets = [
    'Your profile will be hidden',
    'You can reactivate anytime',
    'Your data will remain safe',
  ];

  List<String> _infoBulletTexts = List<String>.from(_defaultInfoBullets);

  @override
  void initState() {
    super.initState();
    _loadDeactivateInfo();
  }

  /// Picks a non-empty string list from common API shapes (`data` wrapper optional).
  List<String>? _parseDeactivateInfoBullets(Map<String, dynamic> json) {
    Map<String, dynamic> map = json;
    final nested = json['data'];
    if (nested is Map<String, dynamic>) {
      map = nested;
    }
    const keys = [
      'bullets',
      'items',
      'points',
      'messages',
      'infoItems',
      'keyPoints',
      'highlights',
    ];
    for (final key in keys) {
      final v = map[key];
      if (v is List && v.isNotEmpty) {
        final strings = v
            .map((e) => e.toString())
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
        if (strings.isNotEmpty) {
          return strings;
        }
      }
    }
    return null;
  }

  Future<void> _loadDeactivateInfo() async {
    try {
      final raw = await sl<AuthRemoteDataSource>().getDeactivateInfo();
      if (!mounted) return;
      final bullets = _parseDeactivateInfoBullets(raw);
      if (bullets != null && bullets.isNotEmpty) {
        setState(() {
          _infoBulletTexts = bullets;
        });
      }
    } catch (_) {
      // Keep default copy on failure
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _showCountrySelector() async {
    final country = await CountrySelectionBottomSheet.show(
      context,
      selectedCountryCode: _selectedCountryCode,
    );

    if (country != null && mounted) {
      setState(() {
        _selectedCountryCode = country.code;
        _selectedCountry = country.name;
        _selectedFlagAsset = country.flagAsset;
      });
    }
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     backgroundColor: const Color(0xFF111111),
  //     body: SafeArea(
  //       bottom: false,
  //       child: Column(
  //         children: [
  //           _HeaderSection(),
  //           SizedBox(height: 32.h),
  //           _ShieldIcon(),
  //           SizedBox(height: 8.h),
  //           _DescriptionText(),
  //           SizedBox(height: 32.h),
  //           Expanded(
  //             child: SingleChildScrollView(
  //               padding: EdgeInsets.symmetric(horizontal: 18.w),
  //               child: Column(
  //                 children: [
  //                   _PhoneInputSection(
  //                     phoneController: _phoneController,
  //                     selectedCountryCode: _selectedCountryCode,
  //                     selectedCountry: _selectedCountry,
  //                     flagAsset: _selectedFlagAsset,
  //                     onCountryTap: _showCountrySelector,
  //                   ),
  //                   SizedBox(height: 20.h),
  //                 ],
  //               ),
  //             ),
  //           ),
  //           _DeactivateButton(
  //             phoneController: _phoneController,
  //             countryCode: _selectedCountryCode,
  //           ),
  //           SizedBox(height: 20.h),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     backgroundColor: const Color(0xFF111111),
  //     body: SafeArea(
  //       bottom: false,
  //       child: Column(
  //         children: [
  //           _HeaderSection(),
  //           SizedBox(height: 32.h),
  //           _ShieldIcon(),
  //           SizedBox(height: 8.h),
  //           _DescriptionText(),
  //           SizedBox(height: 24.h),
  //
  //           /// 🔥 STEP 1: INFO STATE
  //           if (!_showInput) ...[
  //             Padding(
  //               padding: EdgeInsets.symmetric(horizontal: 20.w),
  //               child: Text(
  //                 "• Your profile will be hidden\n"
  //                     "• You can reactivate anytime\n"
  //                     "• Your data will remain safe",
  //                 style: AppTypography.bodyMedium.copyWith(
  //                   color: Colors.white.withOpacity(0.6),
  //                   fontSize: 13.sp,
  //                 ),
  //               ),
  //             ),
  //             SizedBox(height: 24.h),
  //
  //             /// 🔥 CONTINUE BUTTON
  //             Padding(
  //               padding: EdgeInsets.symmetric(horizontal: 18.w),
  //               child: GestureDetector(
  //                 onTap: () {
  //                   setState(() {
  //                     _showInput = true;
  //                   });
  //                 },
  //                 child: Container(
  //                   height: 50.h,
  //                   width: double.infinity,
  //                   decoration: BoxDecoration(
  //                     gradient: const LinearGradient(
  //                       colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
  //                     ),
  //                     borderRadius: BorderRadius.circular(12.r),
  //                   ),
  //                   child: Center(
  //                     child: Text(
  //                       "Continue",
  //                       style: AppTypography.bodyMedium.copyWith(
  //                         color: Colors.white,
  //                         fontSize: 16.sp,
  //                         fontWeight: FontWeight.w600,
  //                       ),
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //             ),
  //
  //             SizedBox(height: 20.h),
  //           ]
  //
  //           /// 🔥 STEP 2: INPUT STATE
  //           else ...[
  //             Expanded(
  //               child: SingleChildScrollView(
  //                 padding: EdgeInsets.symmetric(horizontal: 18.w),
  //                 child: Column(
  //                   children: [
  //                     _PhoneInputSection(
  //                       phoneController: _phoneController,
  //                       selectedCountryCode: _selectedCountryCode,
  //                       selectedCountry: _selectedCountry,
  //                       flagAsset: _selectedFlagAsset,
  //                       onCountryTap: _showCountrySelector,
  //                     ),
  //                     SizedBox(height: 20.h),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //
  //             /// 🔥 ORIGINAL BUTTON (UNCHANGED)
  //             _DeactivateButton(
  //               phoneController: _phoneController,
  //               countryCode: _selectedCountryCode,
  //             ),
  //
  //             SizedBox(height: 20.h),
  //           ],
  //         ],
  //       ),
  //     ),
  //   );
  // }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _HeaderSection(),

            SizedBox(height: 28.h),

            /// 🔥 ICON
            _ShieldIcon(),

            SizedBox(height: 16.h),

            /// 🔥 DESCRIPTION CENTERED
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: _DescriptionText(),
            ),

            SizedBox(height: 20.h),

            /// 🔥 STEP 1: INFO STATE (PREMIUM)
            if (!_showInput) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  children: [
                    for (var i = 0; i < _infoBulletTexts.length; i++) ...[
                      if (i > 0) SizedBox(height: 8.h),
                      _infoItem(_infoBulletTexts[i]),
                    ],
                  ],
                ),
              ),

              // SizedBox(height: 278.h),
              const Spacer(),

              /// 🔥 PREMIUM BUTTON
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _showInput = true;
                    });
                  },
                  child: Container(
                    height: 54.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                      ),
                      borderRadius: BorderRadius.circular(16.r),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF467E).withValues(alpha: 0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        "Continue",
                        style: AppTypography.bodyMedium.copyWith(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 20.h),
            ]
            /// 🔥 STEP 2: INPUT STATE
            else ...[
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 18.w),
                  child: Column(
                    children: [
                      _PhoneInputSection(
                        phoneController: _phoneController,
                        selectedCountryCode: _selectedCountryCode,
                        selectedCountry: _selectedCountry,
                        flagAsset: _selectedFlagAsset,
                        onCountryTap: _showCountrySelector,
                      ),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),

              _DeactivateButton(
                phoneController: _phoneController,
                countryCode: _selectedCountryCode,
              ),

              SizedBox(height: 20.h),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoItem(String text) {
    return Row(
      children: [
        Container(
          width: 6.w,
          height: 6.w,
          decoration: const BoxDecoration(
            color: Color(0xFFFF6A88),
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 24.h, 18.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20.w,
              ),
            ),
          ),
          SizedBox(width: 20.w),
          Text(
            'Deactivate my account',
            textAlign: TextAlign.center,
            style: AppTypography.h3.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShieldIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        'assets/icons/social/deactivate_shield.webp',
        width: 70.w,
        height: 70.w,
        fit: BoxFit.contain,
      ),
    );
  }
}

class _DescriptionText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Text.rich(
        TextSpan(
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white.withValues(alpha: 0.5),
            height: 1.4,
          ),
          children: [
            // const TextSpan(
            //   text:
            //       "Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. ",
            // ),
            const TextSpan(
              text:
                  "Deactivating your account will temporarily disable your profile, posts, and activity. "
                  "You can reactivate anytime by logging back in. "
                  "Your data will remain सुरक्षित. ",
            ),
            WidgetSpan(
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                ).createShader(bounds),
                child: Text(
                  'Learn more',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _PhoneInputSection extends StatelessWidget {
  const _PhoneInputSection({
    required this.phoneController,
    required this.selectedCountryCode,
    required this.selectedCountry,
    required this.flagAsset,
    required this.onCountryTap,
  });

  final TextEditingController phoneController;
  final String selectedCountryCode;
  final String selectedCountry;
  final String flagAsset;
  final VoidCallback onCountryTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          _CountrySelector(
            country: selectedCountry,
            countryCode: selectedCountryCode,
            flagAsset: flagAsset,
            onTap: onCountryTap,
          ),
          Container(
            height: 1.h,
            margin: EdgeInsets.symmetric(horizontal: 12.75.w),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
            ),
          ),
          _PhoneNumberInput(
            controller: phoneController,
            countryCode: selectedCountryCode,
          ),
        ],
      ),
    );
  }
}

class _CountrySelector extends StatelessWidget {
  const _CountrySelector({
    required this.country,
    required this.countryCode,
    required this.flagAsset,
    required this.onTap,
  });

  final String country;
  final String countryCode;
  final String flagAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.75.w, vertical: 13.h),
        child: Row(
          children: [
            SvgPicture.asset(
              flagAsset,
              width: 25.w,
              height: 25.w,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 34.w,
                  height: 34.w,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(17.r),
                  ),
                );
              },
            ),
            SizedBox(width: 10.w),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
              ).createShader(bounds),
              child: Text(
                country,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 18.w,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

class _PhoneNumberInput extends StatelessWidget {
  const _PhoneNumberInput({
    required this.controller,
    required this.countryCode,
  });

  final TextEditingController controller;
  final String countryCode;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.75.w, vertical: 13.h),
      child: Row(
        children: [
          Text(
            countryCode,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          SizedBox(width: 2.5.w),
          Container(
            width: 1.w,
            height: 20.h,
            color: Colors.white.withValues(alpha: 0.1),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.phone,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.5),
              ),
              decoration: InputDecoration(
                hintText: 'phone number',
                hintStyle: AppTypography.bodyMedium.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.5),
                ),
                border: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeactivateButton extends StatefulWidget {
  const _DeactivateButton({
    required this.phoneController,
    required this.countryCode,
  });

  final TextEditingController phoneController;
  final String countryCode;

  @override
  State<_DeactivateButton> createState() => _DeactivateButtonState();
}

class _DeactivateButtonState extends State<_DeactivateButton> {
  bool _isLoading = false;

  // String _formatPhoneNoForApi() {
  //   final digitsOnly = widget.countryCode.replaceAll(RegExp(r'[^\d]'), '') +
  //       widget.phoneController.text.replaceAll(RegExp(r'[^\d]'), '');
  //   return digitsOnly;
  // }

  String _formatPhoneNoForApi() {
    return widget.phoneController.text.replaceAll(RegExp(r'[^\d]'), '');
  }

  Future<void> _onDeactivatePressed(BuildContext context) async {
    final phoneDigits = widget.phoneController.text.replaceAll(
      RegExp(r'[^\d]'),
      '',
    );
    if (phoneDigits.isEmpty) {
      AppSnackbar.showError('Please enter your phone number');
      return;
    }

    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      final phoneNo = _formatPhoneNoForApi();
      final authDataSource = sl<AuthRemoteDataSource>();
      final response = await authDataSource.sendOtpForDeactivate(
        phoneNo,
        widget.countryCode,
      );

      if (context.mounted) {
        final phoneNumber = widget.phoneController.text;
        context.push(
          AppRoutes.socialDeactivateAccountOtp,
          extra: <String, dynamic>{
            'phoneNumber': phoneNumber,
            'countryCode': widget.countryCode,
            'debugOtp': response.otp,
          },
        );
      }
    } catch (e) {
      if (context.mounted) {
        AppSnackbar.showError(e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Container(
        width: double.infinity,
        height: 51.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _isLoading ? null : () => _onDeactivatePressed(context),
            borderRadius: BorderRadius.circular(10.r),
            child: Center(
              child: _isLoading
                  ? SizedBox(
                      width: 24.w,
                      height: 24.w,
                      child: const ThemedLoader(
                        useLightColor: true,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      'Deactivate account',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 16.sp,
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
