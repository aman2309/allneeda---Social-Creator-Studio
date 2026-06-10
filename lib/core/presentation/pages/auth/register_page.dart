import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/auth/signup_dob_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/utils/phone_formatter.dart';
import 'package:mr_amani_customer_app/core/utils/onboarding_interest_storage.dart';
import 'package:mr_amani_customer_app/core/utils/validators.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_phone_field.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/create_user.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/resend_otp.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Register page with form fields for account creation
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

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
  String? _passwordError;
  bool _isPasswordObscured = true;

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
      _passwordError = null;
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
    }

    final passwordError = Validators.validatePassword(password);
    if (passwordError != null) {
      _passwordError = passwordError;
      hasError = true;
    }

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

    try {
      final formattedPhoneNumber = phoneNumber;

      final dobFormatted =
          '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}';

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
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  SizedBox(height: 40.h),
                  // Title and subtitle
                  Column(
                    children: [
                      Text(
                        localizations.registerCreateAccount,
                        style: GoogleFonts.poppins(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightBlack,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        localizations.registerWelcomeSubtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF7F7D7D),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),
                  // Logo (same as login/signin screen)
                  // REMOVE THIS BLOCK COMPLETELY

                  // SizedBox(
                  //   width: 143.w,
                  //   height: 140.928.h,
                  //   child: ClipRRect(
                  //     borderRadius: BorderRadius.circular(100.r),
                  //     child: Image.asset(
                  //       'assets/images/logo_ellipse.png',
                  //       width: 143.w,
                  //       height: 140.928.h,
                  //       fit: BoxFit.cover,
                  //     ),
                  //   ),
                  // ),
                  SizedBox(height: 22.h),
                  // First Name field
                  AppTextField(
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
                  SizedBox(height: 22.h),
                  // Last Name field
                  AppTextField(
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
                  SizedBox(height: 22.h),

                  AppTextField(
                    label: "Email (Optional)",
                    hintText: "Enter your email",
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
                  SizedBox(height: 22.h),
                  AppTextField(
                    label: localizations.loginPassword,
                    hintText: 'Enter your password',
                    controller: _passwordController,
                    prefixIcon: Icons.lock_outline,
                    obscureText: _isPasswordObscured,
                    errorText: _passwordError,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordObscured
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20.w,
                        color: const Color(0xFF8C8C8C),
                      ),
                      onPressed: () => setState(
                        () => _isPasswordObscured = !_isPasswordObscured,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _passwordError = Validators.validatePassword(value);
                      });
                    },
                  ),
                  SizedBox(height: 22.h),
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
                  SizedBox(height: 22.h),
                  // Date of Birth field
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizations.registerDateOfBirth,
                        style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF424242),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      GestureDetector(
                        onTap: () => _selectDate(context),
                        child: Container(
                          height: 48.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: const Color(0xFFBFBFBF),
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
                                      : Colors.black,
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
                  SizedBox(height: 40.h),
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
                                ? AppColors.brandRed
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
                                  color: Colors.white,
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
                              color: const Color(0xFF505050),
                            ),
                            children: [
                              TextSpan(
                                text: '${localizations.registerAgreeTerms} ',
                              ),
                              TextSpan(
                                text: localizations.registerTermsConditions,
                                style: GoogleFonts.poppins(
                                  fontSize: 12.sp,
                                  color: AppColors.brandRed,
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
                  SizedBox(height: 40.h),
                  // Sign Up button
                  // SizedBox(
                  //   width: 330.w,
                  //   height: 50.h,
                  //   child: ElevatedButton(
                  //     onPressed: !_isLoading
                  //         ? () {
                  //       print(
                  //         'Button pressed - agreeToTerms: $_agreeToTerms, isLoading: $_isLoading',
                  //       );
                  //       _handleSignUp();
                  //     }
                  //         : null,
                  //     style: ElevatedButton.styleFrom(
                  //       backgroundColor: AppColors.brandRed,
                  //       foregroundColor: Colors.white,
                  //       disabledBackgroundColor: AppColors.brandRed.withOpacity(
                  //         0.2,
                  //       ),
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(12.r),
                  //       ),
                  //       elevation: 0,
                  //     ),
                  //     child: _isLoading
                  //         ? SizedBox(
                  //       width: 20.w,
                  //       height: 20.w,
                  //       child: ThemedLoader(useLightColor: true, strokeWidth: 2),
                  //     )
                  //         : Text(
                  //       localizations.registerSignUp,
                  //       style: GoogleFonts.poppins(
                  //         fontSize: 14.sp,
                  //         fontWeight: FontWeight.w600,
                  //         color: Colors.white,
                  //       ),
                  //     ),
                  //   ),
                  // ),

                  // Sign Up button
                  SizedBox(
                    width: 330.w,
                    height: 50.h,
                    child: IgnorePointer(
                      ignoring: _isLoading,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 180),
                        opacity: _isLoading ? 0.85 : 1,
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
                            backgroundColor: AppColors.brandRed,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppColors.brandRed
                                .withValues(alpha: 0.2),
                            disabledForegroundColor: Colors.white,
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            splashFactory: NoSplash.splashFactory,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: _isLoading
                                ? SizedBox(
                                    key: const ValueKey('loader'),
                                    width: 20.w,
                                    height: 20.w,
                                    child: ThemedLoader(
                                      useLightColor: true,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    localizations.registerSignUp,
                                    key: const ValueKey('text'),
                                    style: GoogleFonts.poppins(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ),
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
                            color: AppColors.lightBlack,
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
