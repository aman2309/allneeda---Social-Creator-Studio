import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/features/auth/presentation/auth/signup_dob_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/utils/phone_formatter.dart';
import 'package:mr_amani_customer_app/features/onboarding/data/onboarding_interest_storage.dart';
import 'package:mr_amani_customer_app/core/utils/validators.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_phone_field.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/create_user.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/resend_otp.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/features/account_center/presentation/providers/account_center_provider.dart';
import 'package:mr_amani_customer_app/social_login/auth_controller.dart';

/// Register page with form fields for account creation.
///
/// Also doubles as the Account Center's "Create a new account" (Personal)
/// screen when [accountCenterMode] is true: same form, but submits to the
/// Account Center's `createAccount` API instead of the normal signup API,
/// requires an email (the Account Center API needs one), and hides the
/// parts of the screen (social logins, login link) that don't apply when
/// adding another account to an existing session.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, this.accountCenterMode = false});

  final bool accountCenterMode;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateOfBirthController = TextEditingController();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _emailError;

  bool _agreeToTerms = false;
  String _selectedCountryCode = '+1';
  DateTime? _selectedDate;
  bool _isLoading = false;

  String? _firstNameError;
  String? _lastNameError;
  String? _phoneError;
  String? _dobError;
  String? _termsError;
  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _dateOfBirthController.dispose();
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => SignupDobBottomSheet(initialDate: _selectedDate),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dobError = null; // 🔥 clear error

        _dateOfBirthController.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  // Future<void> _handleSignUp() async {
  //   print('handleSignUp');
  //   if (_isLoading) return;
  //
  //   // Validation
  //   final firstName = _firstNameController.text.trim();
  //   final lastName = _lastNameController.text.trim();
  //   final phoneRaw = _phoneController.text.trim();
  //   final phoneNumber = phoneRaw
  //       .replaceAll(' ', '')
  //       .replaceAll('-', '')
  //       .replaceAll('(', '')
  //       .replaceAll(')', '');
  //
  //   final firstNameError = Validators.validateName(firstName, 'First name');
  //   if (firstNameError != null) {
  //     AppSnackbar.showError(firstNameError, context: context);
  //     return;
  //   }
  //
  //   final lastNameError = Validators.validateName(lastName, 'Last name');
  //   if (lastNameError != null) {
  //     AppSnackbar.showError(lastNameError, context: context);
  //     return;
  //   }
  //
  //   final phoneError = Validators.validatePhone(phoneNumber);
  //   if (phoneError != null) {
  //     AppSnackbar.showError(phoneError, context: context);
  //     return;
  //   }
  //
  //   if (_selectedDate == null) {
  //     AppSnackbar.showError('Please select your date of birth', context: context);
  //     return;
  //   }
  //
  //   final now = DateTime.now();
  //   int age = now.year - _selectedDate!.year;
  //   if (now.month < _selectedDate!.month ||
  //       (now.month == _selectedDate!.month && now.day < _selectedDate!.day)) {
  //     age--;
  //   }
  //   if (age < 18) {
  //     AppSnackbar.showError(
  //       'You must be at least 18 years old to sign up',
  //       context: context,
  //     );
  //     return;
  //   }
  //
  //   if (!_agreeToTerms) {
  //     AppSnackbar.showError('Please agree to terms and conditions', context: context);
  //     return;
  //   }
  //
  //   setState(() {
  //     _isLoading = true;
  //   });
  //
  //   try {
  //     // Format phone number (remove spaces, dashes, parentheses, and country code prefix)
  //     final formattedPhoneNumber = phoneNumber
  //         .replaceAll(' ', '')
  //         .replaceAll('-', '')
  //         .replaceAll('(', '')
  //         .replaceAll(')', '');
  //
  //     // Format date of birth to YYYY-MM-DD
  //     final dobFormatted =
  //         '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}';
  //
  //     // Get saved interests from onboarding
  //     final hobby = await OnboardingInterestStorage.getInterests();
  //
  //     // Call CreateUser use case (no profile image during signup)
  //     final createUser = di.sl<CreateUser>();
  //     final result = await createUser(
  //       CreateUserParams(
  //         firstName: firstName,
  //         lastName: lastName,
  //         phoneNo: formattedPhoneNumber,
  //         dob: dobFormatted,
  //         isAgreeTermsConditions: _agreeToTerms,
  //         roleId: 2,
  //         status: true,
  //         userImage: null,
  //         hobby: hobby,
  //       ),
  //     );
  //
  //     result.fold(
  //       (failure) {
  //         debugPrint('Registration failed: ${failure.message}');
  //         // Error is already handled by error interceptor and shown via snackbar
  //         if (mounted) {
  //           setState(() {
  //             _isLoading = false;
  //           });
  //         }
  //       },
  //       (response) {
  //         debugPrint(
  //           'Registration successful! User ID: ${response.data?.userId}',
  //         );
  //         // User created successfully - call resend OTP and navigate
  //         // Call async method without await (fold doesn't support async callbacks)
  //         // The method handles its own mounted checks and navigation
  //         _handleSignUpSuccess(formattedPhoneNumber).catchError((error) {
  //           debugPrint('Error in _handleSignUpSuccess: $error');
  //           if (mounted) {
  //             setState(() {
  //               _isLoading = false;
  //             });
  //           }
  //         });
  //       },
  //     );
  //   } catch (e) {
  //     if (mounted) {
  //       setState(() {
  //         _isLoading = false;
  //       });
  //     }
  //   }
  // }

  Future<void> _handleSignUp() async {
    if (_isLoading) return;

    setState(() {
      _firstNameError = null;
      _lastNameError = null;
      _phoneError = null;
      _dobError = null;
      _termsError = null;
      _emailError = null;
    });

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    final phoneRaw = _phoneController.text.trim();

    final phoneNumber = phoneRaw
        .replaceAll(' ', '')
        .replaceAll('-', '')
        .replaceAll('(', '')
        .replaceAll(')', '');

    bool hasError = false;

    final firstNameError = Validators.validateName(firstName, 'First name');
    if (firstNameError != null) {
      _firstNameError = firstNameError;
      hasError = true;
    }

    final lastNameError = Validators.validateName(lastName, 'Last name');
    if (lastNameError != null) {
      _lastNameError = lastNameError;
      hasError = true;
    }

    if (email.isNotEmpty) {
      final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
      if (!emailRegex.hasMatch(email)) {
        _emailError = "Invalid email";
        hasError = true;
      }
    } else if (widget.accountCenterMode) {
      // The Account Center's createAccount API requires an email; the
      // standard signup flow leaves it optional.
      _emailError = "Email is required";
      hasError = true;
    }

    // final passwordError = Validators.validatePassword(password);
    // if (passwordError != null) {
    //   _passwordError = passwordError;
    //   hasError = true;
    // }

    final phoneError = Validators.validatePhone(phoneNumber);
    if (phoneError != null) {
      _phoneError = phoneError;
      hasError = true;
    }

    if (_selectedDate == null) {
      _dobError = 'Please select your date of birth';
      hasError = true;
    } else {
      final now = DateTime.now();
      int age = now.year - _selectedDate!.year;

      if (now.month < _selectedDate!.month ||
          (now.month == _selectedDate!.month && now.day < _selectedDate!.day)) {
        age--;
      }

      if (age < 18) {
        _dobError = 'You must be at least 18 years old';
        hasError = true;
      }
    }

    if (!_agreeToTerms) {
      _termsError = 'Please agree to terms';
      hasError = true;
    }

    setState(() {});

    if (hasError) return;

    // ================= ORIGINAL CODE SAME =================
    setState(() {
      _isLoading = true;
    });

    final dobFormatted =
        '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}';

    if (widget.accountCenterMode) {
      await _handleAccountCenterCreateAccount(
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
        email: email,
        dobFormatted: dobFormatted,
      );
      return;
    }

    try {
      final formattedPhoneNumber = phoneNumber;

      final hobby = await OnboardingInterestStorage.getInterests();

      final createUser = di.sl<CreateUser>();
      final result = await createUser(
        CreateUserParams(
          firstName: firstName,
          lastName: lastName,
          phoneNo: formattedPhoneNumber,
          countryCode: _selectedCountryCode,
          dob: dobFormatted,
          isAgreeTermsConditions: _agreeToTerms,
          email: email.isEmpty ? null : email,
          password: password,
          roleId: 2,
          status: true,
          userImage: null,
          hobby: hobby,
        ),
      );

      result.fold(
        (failure) {
          if (mounted) {
            setState(() {
              _isLoading = false;
            });
          }
        },
        (response) {
          _handleSignUpSuccess(
            formattedPhoneNumber,
            registrationOtp: response.data?.otp,
          ).catchError((error) {
            debugPrint('Error in sign up success flow: $error');
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }
          });
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Account Center variant of signup: creates a new Personal account linked
  /// into the current session's group via the Account Center's own
  /// `createAccount` API, then pushes the shared OTP page in "create" mode
  /// (which needs both the phone and email OTP it returns).
  Future<void> _handleAccountCenterCreateAccount({
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String email,
    required String dobFormatted,
  }) async {
    final provider = di.sl<AccountCenterProvider>();
    final fullPhoneNo = '$_selectedCountryCode$phoneNumber'.replaceAll('+', '');

    final result = await provider.createPersonalAccount(
      firstName: firstName,
      lastName: lastName,
      phoneNo: fullPhoneNo,
      email: email,
      dob: dobFormatted,
      isAgreeTermsConditions: _agreeToTerms,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result == null) {
      AppSnackbar.showError(
        provider.errorMessage ?? 'Failed to create account',
        context: context,
      );
      return;
    }

    final phoneOtpParam = result.phoneOtp != null
        ? '&otp=${Uri.encodeComponent(result.phoneOtp!)}'
        : '';
    final emailOtpParam = result.emailOtp != null
        ? '&emailOtp=${Uri.encodeComponent(result.emailOtp!)}'
        : '';
    final route =
        '${AppRoutes.otpVerification}?phoneNumber=${Uri.encodeComponent(fullPhoneNo)}'
        '&email=${Uri.encodeComponent(email)}&accountCenterFlow=create$phoneOtpParam$emailOtpParam';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.push(route);
    });
  }

  Future<void> _handleSignUpSuccess(
    String formattedPhoneNumber, {
    String? registrationOtp,
  }) async {
    debugPrint('_handleSignUpSuccess called with phone: $formattedPhoneNumber');
    if (!mounted) {
      debugPrint('_handleSignUpSuccess: Widget not mounted, returning');
      return;
    }

    // Get the phone number with country code for OTP verification
    final phoneNumberWithCode = '$_selectedCountryCode $formattedPhoneNumber';
    debugPrint('Phone number with code: $phoneNumberWithCode');

    String? otp = registrationOtp?.trim();

    // New create-user responses already include and send the OTP. Fall back to
    // resend only for older responses that do not return an OTP.
    if (otp == null || otp.isEmpty) {
      try {
        final resendOTP = di.sl<ResendOTP>();
        // final resendResult = await resendOTP(
        //   ResendOtpParams(phoneNo: formattedPhoneNumber, role: 'User'),
        // );
        final resendResult = await resendOTP(
          ResendOtpParams(
            phoneNo: formattedPhoneNumber,
            countryCode: _selectedCountryCode,
            role: 'User',
          ),
        ).timeout(const Duration(seconds: 15)); // add timeout

        resendResult.fold(
          (failure) {
            // Error is already handled by error interceptor and shown via snackbar
            // Continue to OTP page even if resend fails
          },
          (otpResponse) {
            // Get OTP from response if available
            otp = otpResponse.otp;
          },
        );

        // Send OTP via Twilio SMS if OTP is available (outside of fold to properly await)
        if (otp != null && otp!.isNotEmpty) {
          try {
            final twilioPhoneNumber = PhoneFormatter.formatForTwilio(
              _selectedCountryCode,
              formattedPhoneNumber,
            );
            final smsBody = 'Your OTP code is: $otp';
            final authRemoteDataSource = di.sl<AuthRemoteDataSource>();
            await authRemoteDataSource.sendTwilioSMS(
              twilioPhoneNumber,
              smsBody,
            );
            debugPrint('Twilio SMS sent successfully to $twilioPhoneNumber');
          } catch (e) {
            // Log error but don't block the flow
            debugPrint('Failed to send Twilio SMS: $e');
          }
        }
      } catch (e) {
        // Continue to OTP page even if resend fails
        debugPrint('Error in resend OTP: $e');
      }
    }

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    // Navigate to OTP verification page with OTP if available
    // Use WidgetsBinding to ensure navigation happens after frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final otpParam = otp != null && otp!.isNotEmpty
          ? '&otp=${Uri.encodeComponent(otp!)}'
          : '';
      final navigationPath =
          '${AppRoutes.otpVerification}?phoneNumber=${Uri.encodeComponent(phoneNumberWithCode)}$otpParam';

      debugPrint('Navigating to OTP page: $navigationPath');

      try {
        context.push(navigationPath);
        debugPrint('Navigation to OTP page completed');
      } catch (e) {
        debugPrint('Error navigating to OTP page: $e');
        // Fallback: try using go_router directly
        if (mounted) {
          GoRouter.of(context).push(navigationPath);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  if (widget.accountCenterMode) ...[
                    Align(
                      alignment: Alignment.topLeft,
                      child: Container(
                        width: 48.w,
                        height: 48.w,
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFF2B2B2B)),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          onPressed: () => context.pop(),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                  ],
                  SizedBox(
                    width: 143.w,
                    height: 151.928.h,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(100.r),
                      child: Image.asset(
                        'assets/images/logo_ellipse.webp',
                        width: 143.w,
                        height: 150.928.h,
                        // fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  // Title and subtitle
                  Column(
                    children: [
                      Text(
                        localizations.registerCreateAccount,
                        style: GoogleFonts.poppins(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimaryDark,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        localizations.registerWelcomeSubtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          // color: const Color(0xFF7F7D7D),
                          color: Colors.white.withValues(alpha: .6),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),

                  SizedBox(height: 15.h),
                  // First Name field
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ShortTextField(
                          borderRadius: BorderRadius.circular(16),
                          borderColor: const Color(0xFF2B2B2B),
                          fillColor: Colors.black,
                          textColor: Colors.white,

                          label: localizations.registerFirstName,
                          hintText: localizations.registerEnterFirstName,
                          controller: _firstNameController,
                          prefixIcon: Icons.person_outline,
                          errorText: _firstNameError,
                          onChanged: (value) {
                            final error = Validators.validateName(
                              value.trim(),
                              'First name',
                            );
                            setState(() {
                              _firstNameError = error;
                            });
                          },
                        ),
                      ),
                      SizedBox(width: 8),
                      // Last Name field
                      Expanded(
                        child: ShortTextField(
                          textColor: Colors.white,

                          fillColor: Colors.black,
                          borderRadius: BorderRadius.circular(16),
                          borderColor: const Color(0xFF2B2B2B),

                          label: localizations.registerLastName,
                          hintText: localizations.registerEnterLastName,
                          controller: _lastNameController,
                          prefixIcon: Icons.person_outline,
                          errorText: _lastNameError,
                          onChanged: (value) {
                            final error = Validators.validateName(
                              value.trim(),
                              'Last name',
                            );
                            setState(() {
                              _lastNameError = error;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 15.h),
                  // Phone Number field
                  AppPhoneField(
                    label: localizations.registerPhoneNumber,
                    hintText: localizations.registerEnterPhoneNumber,
                    controller: _phoneController,
                    initialCountryCode: _selectedCountryCode,
                    onCountryCodeChanged: (code) {
                      setState(() {
                        _selectedCountryCode = code;
                      });
                    },
                    useLightTheme: true,
                    errorText: _phoneError,
                    onChanged: (value) {
                      final phone = value
                          .replaceAll(' ', '')
                          .replaceAll('-', '')
                          .replaceAll('(', '')
                          .replaceAll(')', '');

                      final error = Validators.validatePhone(phone);

                      setState(() {
                        _phoneError = error;
                      });
                    },
                  ),

                  SizedBox(height: 15.h),

                  AppTextField(
                    label: "Email (Optional)",
                    hintText: "Enter your email",
                    fillColor: Colors.black,
                    textColor: Colors.white,

                    borderColor: Color(0xFF2B2B2B),

                    controller: _emailController,
                    prefixIcon: Icons.email_outlined,
                    errorText: _emailError,
                    onChanged: (value) {
                      if (value.isEmpty) {
                        setState(() => _emailError = null);
                        return;
                      }

                      final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                      setState(() {
                        _emailError = emailRegex.hasMatch(value)
                            ? null
                            : "Invalid email";
                      });
                    },
                  ),
                  // SizedBox(height: 22.h),
                  // AppTextField(
                  //   label: localizations.loginPassword,
                  //   hintText: 'Enter your password',
                  //   controller: _passwordController,
                  //   prefixIcon: Icons.lock_outline,
                  //   obscureText: _isPasswordObscured,
                  //   errorText: _passwordError,
                  //   suffixIcon: IconButton(
                  //     icon: Icon(
                  //       _isPasswordObscured
                  //           ? Icons.visibility_off_outlined
                  //           : Icons.visibility_outlined,
                  //       size: 20.w,
                  //       color: const Color(0xFF8C8C8C),
                  //     ),
                  //     onPressed: () => setState(
                  //       () => _isPasswordObscured = !_isPasswordObscured,
                  //     ),
                  //   ),
                  //   onChanged: (value) {
                  //     setState(() {
                  //       _passwordError = Validators.validatePassword(value);
                  //     });
                  //   },
                  // ),
                  SizedBox(height: 15.h),
                  // Date of Birth field
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizations.registerDateOfBirth,
                        style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFFFFFFFF),

                          // color: const Color(0xFF424242),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      GestureDetector(
                        onTap: () => _selectDate(context),
                        child: Container(
                          height: 48.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.black,

                            border: Border.all(
                              color: const Color(0xFF2B2B2B),
                              width: 0.5.w,
                            ),
                            borderRadius: BorderRadius.circular(9.r),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 10.w),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 18.w,
                                color: Colors.grey[600],
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                _dateOfBirthController.text.isEmpty
                                    ? localizations.registerDatePlaceholder
                                    : _dateOfBirthController.text,
                                style: GoogleFonts.poppins(
                                  fontSize: 13.457.sp,
                                  fontWeight: FontWeight.w400,
                                  color: _dateOfBirthController.text.isEmpty
                                      ? const Color(0xFFCCCCCC)
                                      : Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_dobError != null)
                        Padding(
                          padding: EdgeInsets.only(top: 6.h, left: 4.w),
                          child: Text(
                            _dobError!,
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 11.sp,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 15.h),
                  // Terms and conditions checkbox
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _agreeToTerms = !_agreeToTerms;
                            _termsError = null; // 🔥 clear error
                          });
                        },
                        child: Container(
                          width: 14.w,
                          height: 14.h,
                          decoration: BoxDecoration(
                            color: _agreeToTerms
                                ? AppColors.textPrimaryDark
                                : const Color(0xFFF4F9FB),
                            border: Border.all(
                              color: const Color(0xFF7A7D7E),
                              width: 1.w,
                            ),
                            borderRadius: BorderRadius.circular(3.r),
                          ),
                          child: _agreeToTerms
                              ? Icon(
                                  Icons.check,
                                  size: 10.w,
                                  color: Colors.black,
                                )
                              : null,
                        ),
                      ),
                      SizedBox(width: 17.w),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF757575),

                              // color: const Color(0xFF505050),
                            ),
                            children: [
                              TextSpan(
                                text: '${localizations.registerAgreeTerms} ',
                              ),
                              TextSpan(
                                text: localizations.registerTermsConditions,
                                style: GoogleFonts.poppins(
                                  fontSize: 12.sp,
                                  color: AppColors.textPrimaryDark,
                                  fontWeight: FontWeight.w400,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    context.push(AppRoutes.termsConditions);
                                    // TODO: Navigate to terms page
                                  },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_termsError != null)
                    Align(
                      alignment: AlignmentGeometry.topLeft,
                      child: Padding(
                        padding: EdgeInsets.only(top: 6.h),
                        child: Text(
                          _termsError!,
                          style: TextStyle(color: Colors.red, fontSize: 11.sp),
                        ),
                      ),
                    ),
                  SizedBox(height: 20.h),

                  // Sign Up button
                  SizedBox(
                    width: 330.w, // same width
                    height: 52.h, // figma height
                    child: IgnorePointer(
                      ignoring: _isLoading,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 180),
                        opacity: _isLoading ? 0.85 : 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16.r),
                            gradient: const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Color(0xFF299FF1), // Blue
                                Color(0xFFB33BC2), // Purple
                                Color(0xFFF9246B), // Pink
                              ],
                            ),
                          ),
                          child: ElevatedButton(
                            onPressed: () async {
                              if (_isLoading) return;

                              FocusScope.of(context).unfocus();

                              debugPrint(
                                'Button pressed - agreeToTerms: $_agreeToTerms, isLoading: $_isLoading',
                              );

                              await _handleSignUp();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              shadowColor: Colors.transparent,
                              surfaceTintColor: Colors.transparent,
                              elevation: 0,
                              splashFactory: NoSplash.splashFactory,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: _isLoading
                                  ? SizedBox(
                                      key: const ValueKey('loader'),
                                      width: 20.w,
                                      height: 20.w,
                                      child: const ThemedLoader(
                                        useLightColor: true,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      localizations.registerSignUp,
                                      key: const ValueKey('text'),
                                      style: GoogleFonts.poppins(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 1,
                          color: Colors.white.withValues(alpha: 0.15),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Text(
                          'Or login with',
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w300,
                            color: Colors.white,
                            height: 1,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: 1,
                          color: Colors.white.withValues(alpha: 0.15),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 54.h),
                  // Social login buttons
                  SizedBox(
                    width: 341.w,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        /// GOOGLE
                        _SocialLoginButton(
                          iconPath: 'assets/icons/google_icon.svg',
                          // onPressed: controller.googleLogin,
                          onPressed: () {
                            context.read<AuthController>().googleLogin(context);
                          },
                        ),

                        /// FACEBOOK
                        _SocialLoginButton(
                          iconPath: 'assets/icons/facebook_icon.svg',
                          onPressed: () {
                            context.read<AuthController>().facebookLogin(
                              context,
                            );
                          },
                        ),

                        /// APPLE (ONLY iOS)
                        if (Platform.isIOS)
                          _SocialLoginButton(
                            iconPath: 'assets/icons/apple_icon.svg',
                            onPressed: () {},
                            // onPressed: controller.appleLogin,
                          ),

                        /// TWITTER
                        _SocialLoginButton(
                          iconPath: 'assets/icons/twitter_icon.svg',
                          // onPressed: controller.twitterLogin,
                          onPressed: () {
                            context.read<AuthController>().twitterLogin(
                              context,
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20.h),

                  // Login link
                  RichText(
                    text: TextSpan(
                      style: GoogleFonts.poppins(
                        fontSize: 14.667.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF505050),
                      ),
                      children: [
                        TextSpan(
                          text: '${localizations.registerAlreadyHaveAccount} ',
                        ),
                        TextSpan(
                          text: localizations.registerLogin,
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFFFFFFF),
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              context.push(AppRoutes.login);
                            },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialLoginButton extends StatelessWidget {
  final String iconPath;
  final VoidCallback onPressed;

  const _SocialLoginButton({required this.iconPath, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 60.w,
        height: 60.h,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF171717), width: 1.w),
          borderRadius: BorderRadius.circular(30.r),
        ),
        child: Center(
          child: SvgPicture.asset(
            iconPath,
            width: 28.w,
            height: 28.h,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
