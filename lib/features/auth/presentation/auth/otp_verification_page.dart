import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/services/deep_link_service.dart';
import 'package:mr_amani_customer_app/core/presentation/widgets/auth/otp_input_widget.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/utils/otp_service.dart';
import 'package:mr_amani_customer_app/core/utils/phone_formatter.dart';
import 'package:mr_amani_customer_app/core/utils/app_session.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/services/firebase_push_notification_service.dart';
import 'package:mr_amani_customer_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:mr_amani_customer_app/features/auth/domain/entities/verify_otp_response.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/resend_otp.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/update_location.dart';
import 'package:mr_amani_customer_app/features/auth/domain/usecases/verify_otp.dart';
import 'package:mr_amani_customer_app/core/services/permission_helper.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/features/account_center/presentation/providers/account_center_provider.dart';
import 'package:permission_handler/permission_handler.dart';

final GlobalKey<OtpInputWidgetState> _otpKey = GlobalKey<OtpInputWidgetState>();
final GlobalKey<OtpInputWidgetState> _emailOtpKey =
    GlobalKey<OtpInputWidgetState>();

/// OTP verification page.
///
/// Also doubles as the Account Center's OTP step when [accountCenterFlow]
/// is set:
/// - `'link'`: verifying an existing account's phone number to link it into
///   the current Account Center group (same single-OTP UI as standard).
/// - `'create'`: verifying a brand-new Account Center account, which needs
///   both the phone AND email OTP it was issued, so a second OTP input is
///   shown.
///
/// Left `null` (the default), behavior is unchanged from before.
class OtpVerificationPage extends StatefulWidget {
  const OtpVerificationPage({
    super.key,
    this.phoneNumber,
    this.email,
    this.otp,
    this.emailOtp,
    this.accountCenterFlow,
  });

  final String? phoneNumber;
  final String? email;
  final String? otp;

  /// Debug email OTP echoed back by the Account Center `createAccount` API
  /// (`accountCenterFlow == 'create'` only).
  final String? emailOtp;

  /// `'link'` or `'create'`, or `null` for the standard auth flow.
  final String? accountCenterFlow;

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  String _otp = '';
  int _remainingSeconds = 30;
  Timer? _timer;
  bool _isTimerActive = true;
  bool _isVerifying = false;
  bool _isResending = false;
  final LocalAuthentication _localAuth = LocalAuthentication();
  String? _debugOtp;

  // Account Center "create" mode only: second OTP input for the email code.
  String _emailOtp = '';

  // @override
  // void initState() {
  //   super.initState();
  //   _startTimer();
  //   // Use OTP from route parameter if available, otherwise load from service
  //   if (widget.otp != null) {
  //     debugPrint('OTP received from route: ${widget.otp}');
  //     setState(() {
  //       _debugOtp = widget.otp;
  //     });
  //   } else {
  //     _loadDebugOtp();
  //   }
  // }

  @override
  void initState() {
    super.initState();
    _startTimer();

    if (widget.otp != null && widget.otp!.isNotEmpty) {
      _debugOtp = widget.otp;
      _autofillOtp(widget.otp!);
    } else if (widget.accountCenterFlow == null) {
      // The persisted "last debug OTP" fallback only applies to the
      // standard login/signup flow.
      _loadDebugOtp();
    }

    if (widget.accountCenterFlow == 'create' &&
        widget.emailOtp != null &&
        widget.emailOtp!.isNotEmpty) {
      _autofillEmailOtp(widget.emailOtp!);
    }
  }

  void _autofillOtp(String otp) {
    final digits = otp.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return;

    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        _otp = digits;
        _otpKey.currentState?.setOtp(digits);
      });
    });
  }

  void _autofillEmailOtp(String otp) {
    final digits = otp.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return;

    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        _emailOtp = digits;
        _emailOtpKey.currentState?.setOtp(digits);
      });
    });
  }

  Future<void> _loadDebugOtp() async {
    if (kDebugMode && _debugOtp == null) {
      final otp = await OtpService.getDebugOtp();
      if (mounted) {
        setState(() {
          _debugOtp = otp;
        });
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    // Cancel existing timer if any
    _timer?.cancel();

    _remainingSeconds = 30;
    _isTimerActive = true;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_remainingSeconds > 0) {
            _remainingSeconds--;
          } else {
            _isTimerActive = false;
            timer.cancel();
            _timer = null;
          }
        });
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _resendCode() async {
    if (_isResending) return;

    if (widget.accountCenterFlow == 'link') {
      await _resendLinkAccountOtp();
      return;
    }

    setState(() {
      _isResending = true;
    });

    try {
      final formattedPhone = widget.phoneNumber ?? '';
      final phoneNo = _extractPhoneNumber(formattedPhone);
      final countryCode = _extractCountryCode(formattedPhone);
      final resendOTP = sl<ResendOTP>();
      final resendResult = await resendOTP(
        ResendOtpParams(
          phoneNo: phoneNo,
          countryCode: countryCode,
          role: 'User',
        ),
      );

      resendResult.fold(
        (failure) {
          // Error is already handled by error interceptor and shown via snackbar
          if (mounted) {
            setState(() {
              _isResending = false;
            });
          }
        },
        (response) async {
          // OTP resent successfully - update UI with new OTP
          if (mounted) {
            // Update debug OTP if available in response
            if (response.otp != null && kDebugMode) {
              await OtpService.saveDebugOtp(response.otp!);
            }

            // Send OTP via Twilio SMS if OTP is available
            if (response.otp != null && response.otp!.isNotEmpty) {
              try {
                // Extract country code and phone number from formatted phone
                final formattedPhone = widget.phoneNumber ?? '';
                final countryCode = _extractCountryCode(formattedPhone);
                final phoneNo = _extractPhoneNumber(formattedPhone);
                final twilioPhoneNumber = PhoneFormatter.formatForTwilio(
                  countryCode,
                  phoneNo,
                );
                final smsBody = 'Your OTP code is: ${response.otp}';
                final authRemoteDataSource = sl<AuthRemoteDataSource>();
                await authRemoteDataSource.sendTwilioSMS(
                  twilioPhoneNumber,
                  smsBody,
                );
                debugPrint(
                  'Twilio SMS sent successfully to $twilioPhoneNumber',
                );
              } catch (e) {
                // Log error but don't block the flow
                debugPrint('Failed to send Twilio SMS: $e');
              }
            }

            _startTimer();

            final newOtp = response.otp?.trim();
            if (mounted) {
              setState(() {
                _otp = '';
                _otpKey.currentState?.clearOtp();
                if (newOtp != null && kDebugMode) {
                  _debugOtp = newOtp;
                }
                _isResending = false;
              });

              if (newOtp != null && newOtp.isNotEmpty) {
                _autofillOtp(newOtp);
              }
            }
          }
        },
      );
    } catch (e) {
      // Error is already handled by error interceptor and shown via snackbar
      if (mounted) {
        setState(() {
          _isResending = false;
        });
      }
    }
  }

  // void _onOtpChanged(String otp) {
  //   setState(() {
  //     _otp = otp;
  //   });
  //   if (otp.length == 4) {
  //     _verifyOtp(otp);
  //   }
  // }
  void _onOtpChanged(String otp) {
    setState(() {
      _otp = otp;
    });
    if (otp.length == 4) {
      FocusScope.of(context).unfocus();
    }
  }

  void _onEmailOtpChanged(String otp) {
    setState(() {
      _emailOtp = otp;
    });
    if (otp.length == 4) {
      FocusScope.of(context).unfocus();
    }
  }

  /// `create` mode needs both codes; every other mode just needs the phone
  /// (or email) code shown on screen.
  bool get _canSubmitOtp {
    if (widget.accountCenterFlow == 'create') {
      return _otp.length == 4 && _emailOtp.length == 4;
    }
    return _otp.length == 4;
  }

  // Future<void> _verifyOtp(String otp) async {
  //   if (otp.length == 4 && !_isVerifying) {
  //     setState(() {
  //       _isVerifying = true;
  //     });
  //
  //     try {
  //       // Step 1: Verify OTP with API
  //       final phoneNo = _extractPhoneNumber(widget.phoneNumber ?? '');
  //       final hobby = await OnboardingInterestStorage.getInterests();
  //       final verifyOTP = sl<VerifyOTP>();
  //       final verifyResult = await verifyOTP(
  //         VerifyOtpParams(
  //           phoneNo: phoneNo,
  //           otp: otp,
  //           role: 'User',
  //           hobby: hobby,
  //         ),
  //       );
  //
  //       // Handle verification result
  //       VerifyOtpResponse? verifyResponse;
  //       verifyResult.fold(
  //         (failure) {
  //           // Error is already handled by error interceptor and shown via snackbar
  //           debugPrint('❌ OTP verification failed: ${failure.message}');
  //           if (mounted) {
  //             setState(() {
  //               _isVerifying = false;
  //             });
  //           }
  //         },
  //         (response) {
  //           verifyResponse = response;
  //         },
  //       );
  //
  //       // If verification failed, return early
  //       if (verifyResponse == null) {
  //         return;
  //       }
  //
  //       debugPrint('✅ OTP verified successfully');
  //
  //       // Save tokens
  //       if (verifyResponse!.token != null) {
  //         await TokenStorage.saveAccessToken(verifyResponse!.token!);
  //         debugPrint('✅ Access token saved');
  //       }
  //       if (verifyResponse!.refreshToken != null) {
  //         await TokenStorage.saveRefreshToken(verifyResponse!.refreshToken!);
  //         debugPrint('✅ Refresh token saved');
  //       }
  //       if (verifyResponse!.userId != null) {
  //         await TokenStorage.saveUserId(verifyResponse!.userId!);
  //         debugPrint('✅ User ID saved: ${verifyResponse!.userId}');
  //       }
  //
  //       // Step 2: Check location permission (no request - permissions flow only)
  //       debugPrint('📍 Checking location permission...');
  //       if (!mounted) return;
  //       final locationGranted = await PermissionHelper.instance.checkLocationForFeature(
  //         context,
  //         featureName: 'app',
  //       );
  //
  //       if (!locationGranted) {
  //         debugPrint('❌ Location permission denied');
  //         if (mounted) {
  //           setState(() {
  //             _isVerifying = false;
  //           });
  //         }
  //         return;
  //       }
  //       debugPrint('✅ Location permission granted');
  //
  //       // Step 2.1: Get current location and update it
  //       debugPrint('📍 Getting current location...');
  //       try {
  //         final position = await Geolocator.getCurrentPosition(
  //           desiredAccuracy: LocationAccuracy.high,
  //         );
  //         debugPrint(
  //           '📍 Location obtained: ${position.latitude}, ${position.longitude}',
  //         );
  //
  //         // Update location via API
  //         final updateLocation = sl<UpdateLocation>();
  //         final updateResult = await updateLocation(
  //           UpdateLocationParams(
  //             coordinates: [position.longitude, position.latitude],
  //           ),
  //         );
  //
  //         updateResult.fold(
  //           (failure) {
  //             // Error is already handled by error interceptor and shown via snackbar
  //             debugPrint('❌ Location update failed: ${failure.message}');
  //             // Continue with flow even if location update fails
  //           },
  //           (response) {
  //             debugPrint('✅ Location updated successfully');
  //           },
  //         );
  //       } catch (e) {
  //         debugPrint('❌ Error getting/updating location: $e');
  //         // Continue with flow even if location update fails
  //       }
  //
  //       // Step 3: Request biometric authentication
  //       debugPrint('🔐 Requesting biometric authentication...');
  //       final biometricSuccess = await _authenticateWithBiometrics();
  //
  //       if (!biometricSuccess) {
  //         debugPrint('❌ Biometric authentication failed');
  //         if (mounted) {
  //           _showPermissionDeniedDialog(
  //             'Biometric Authentication Required',
  //             'Please authenticate using your biometric to continue.',
  //           );
  //           setState(() {
  //             _isVerifying = false;
  //           });
  //         }
  //         return;
  //       }
  //       debugPrint('✅ Biometric authentication successful');
  //
  //       // Step 4: Clear debug OTP and onboarding interests after successful verification
  //       await OtpService.clearDebugOtp();
  //       await OnboardingInterestStorage.clearInterests();
  //       debugPrint('✅ Debug OTP and interests cleared');
  //
  //       // Step 5: Navigate to dashboard (or shared reel if opened from deep link)
  //       if (mounted) {
  //         final pendingPostId = await DeepLinkService.consumePendingPostId();
  //         if (pendingPostId != null) {
  //           debugPrint('🚀 Navigating to shared reel: $pendingPostId');
  //           context.go('${AppRoutes.socialNavigation}?tab=0&pendingPostId=$pendingPostId');
  //         } else {
  //           debugPrint('🚀 Navigating to social navigation...');
  //           context.go(AppRoutes.socialNavigation);
  //         }
  //         debugPrint('✅ Navigation completed');
  //       }
  //     } catch (e) {
  //       // Error is already handled by error interceptor and shown via snackbar
  //       if (mounted) {
  //         setState(() {
  //           _isVerifying = false;
  //         });
  //       }
  //     }
  //   }
  // }

  Future<void> _verifyOtp(String otp) async {
    if (otp.length == 4 && !_isVerifying) {
      if (widget.accountCenterFlow == 'link') {
        await _verifyLinkAccountOtp(otp);
        return;
      }

      setState(() {
        _isVerifying = true;
      });

      try {
        // Step 1: Verify OTP with API
        // final formattedPhone = widget.phoneNumber ?? '';
        // final phoneNo = _extractPhoneNumber(formattedPhone);
        // final countryCode = _extractCountryCode(formattedPhone);
        // final verifyOTP = sl<VerifyOTP>();
        // final verifyResult = await verifyOTP(
        //   VerifyOtpParams(phoneNo: phoneNo, countryCode: countryCode, otp: otp),
        // );

        // Handle verification result
        VerifyOtpResponse? verifyResponse;

        if (widget.email != null && widget.email!.isNotEmpty) {
          debugPrint('📧 Email OTP Verification');
          debugPrint('📧 Email: ${widget.email}');
          debugPrint('📧 OTP: $otp');

          final verifyOTP = sl<VerifyOTP>();

          final verifyResult = await verifyOTP(
            VerifyOtpParams(
              phoneNo: '',
              countryCode: '',
              email: widget.email!,
              otp: otp,
            ),
          );

          verifyResult.fold(
            (failure) {
              debugPrint('❌ Email OTP verification failed: ${failure.message}');
              if (mounted) {
                setState(() {
                  _isVerifying = false;
                });
              }
            },
            (response) {
              verifyResponse = response;
            },
          );
        } else {
          debugPrint('📱 Phone OTP Verification');

          final formattedPhone = widget.phoneNumber ?? '';
          final phoneNo = _extractPhoneNumber(formattedPhone);
          final countryCode = _extractCountryCode(formattedPhone);

          debugPrint('📱 PhoneNo: $phoneNo');
          debugPrint('📱 CountryCode: $countryCode');
          debugPrint('📱 OTP: $otp');

          final verifyOTP = sl<VerifyOTP>();

          final verifyResult = await verifyOTP(
            VerifyOtpParams(
              phoneNo: phoneNo,
              countryCode: countryCode,
              otp: otp,
            ),
          );

          verifyResult.fold(
            (failure) {
              debugPrint('❌ Phone OTP verification failed: ${failure.message}');
              if (mounted) {
                setState(() {
                  _isVerifying = false;
                });
              }
            },
            (response) {
              verifyResponse = response;
            },
          );
        }

        // Verification failed
        if (verifyResponse == null) {
          debugPrint('❌ verifyResponse is null');
          return;
        }

        debugPrint('✅ OTP verified successfully');

        if (verifyResponse!.token != null) {
          await TokenStorage.saveAccessToken(verifyResponse!.token!);
          debugPrint('✅ Access token saved');
        }

        if (verifyResponse!.refreshToken != null) {
          await TokenStorage.saveRefreshToken(verifyResponse!.refreshToken!);
          debugPrint('✅ Refresh token saved');
        }

        /// ---------------- SAVE IDS ----------------

        debugPrint("🔍 RAW userId (numeric): ${verifyResponse!.userId}");
        debugPrint("🔍 RAW mongoId: ${verifyResponse!.mongoId}");

        if (verifyResponse!.userId != null) {
          await TokenStorage.saveUserId(verifyResponse!.userId!);
          debugPrint('✅ userId saved: ${verifyResponse!.userId}');
        }

        if (verifyResponse!.mongoId != null) {
          await TokenStorage.saveMongoUserId(verifyResponse!.mongoId!);
          debugPrint('✅ mongoId saved: ${verifyResponse!.mongoId}');
        }

        // Registration is idempotent and now runs only after auth is available.
        await FirebasePushNotificationService.instance.registerCurrentToken();

        /// ---------------- VERIFY SAVED VALUES ----------------

        await TokenStorage.getUserId();
        await TokenStorage.getMongoUserId();

        await TokenStorage.saveFirstName(verifyResponse!.firstName ?? "");
        await TokenStorage.saveLastName(verifyResponse!.lastName ?? "");
        await TokenStorage.saveProfileImage(verifyResponse!.profileImage ?? "");

        // debugPrint('📍 Checking location permission...');
        // if (!mounted) return;
        // final locationGranted = await PermissionHelper.instance.checkLocationForFeature(
        //   context,
        //   featureName: 'app',
        // );
        //
        // if (!locationGranted) {
        //   debugPrint('❌ Location permission denied');
        //   if (mounted) {
        //     setState(() {
        //       _isVerifying = false;
        //     });
        //   }
        //   return;
        // }
        // debugPrint('✅ Location permission granted');

        // // Step 2.2: Request camera permission (for post creation, AR, etc.)
        // debugPrint('📷 Requesting camera permission...');
        // await Permission.camera.request();
        // debugPrint('✅ Camera permission requested');
        //
        // // Step 2.3: Request microphone permission (for video/audio recording, live streaming)
        // debugPrint('🎤 Requesting microphone permission...');
        // await Permission.microphone.request();
        // debugPrint('✅ Microphone permission requested');

        // 📷 Camera Permission
        debugPrint('📷 Requesting camera permission...');
        PermissionStatus cameraStatus = await Permission.camera.request();

        if (cameraStatus.isGranted) {
          debugPrint('✅ Camera permission granted');
        } else if (cameraStatus.isDenied) {
          debugPrint('❌ Camera permission denied');
        } else if (cameraStatus.isPermanentlyDenied) {
          debugPrint('⚠️ Camera permanently denied');
          await openAppSettings();
        }

        // 🎤 Microphone Permission
        debugPrint('🎤 Requesting microphone permission...');
        PermissionStatus micStatus = await Permission.microphone.request();

        if (micStatus.isGranted) {
          debugPrint('✅ Microphone permission granted');
        } else if (micStatus.isDenied) {
          debugPrint('❌ Microphone permission denied');
        } else if (micStatus.isPermanentlyDenied) {
          debugPrint('⚠️ Microphone permanently denied');
          await openAppSettings();
        }
        // Step 2.1: Update location only if permission is already allowed.
        debugPrint('📍 Checking location access for optional update...');
        try {
          final position = await PermissionHelper.instance
              .getCurrentPositionIfAllowed();
          if (position == null) {
            debugPrint(
              '📍 Location update skipped because access is not allowed',
            );
          } else {
            debugPrint(
              '📍 Location obtained: ${position.latitude}, ${position.longitude}',
            );

            // Update location via API
            final updateLocation = sl<UpdateLocation>();
            final updateResult = await updateLocation(
              UpdateLocationParams(
                coordinates: [position.longitude, position.latitude],
              ),
            );

            updateResult.fold(
              (failure) {
                // Error is already handled by error interceptor and shown via snackbar
                debugPrint('❌ Location update failed: ${failure.message}');
                // Continue with flow even if location update fails
              },
              (response) {
                debugPrint('✅ Location updated successfully');
              },
            );
          }
        } catch (e) {
          debugPrint('❌ Error getting/updating location: $e');
          // Continue with flow even if location update fails
        }

        // Step 3: Request biometric authentication
        debugPrint('🔐 Requesting biometric authentication...');
        final biometricSuccess = await _authenticateWithBiometrics();

        if (!biometricSuccess) {
          debugPrint('❌ Biometric authentication failed');
          if (mounted) {
            _showPermissionDeniedDialog(
              'Biometric Authentication Required',
              'Please authenticate using your biometric to continue.',
            );
            setState(() {
              _isVerifying = false;
            });
          }
          return;
        }
        debugPrint('✅ Biometric authentication successful');

        // Step 4: Clear debug OTP after successful verification
        await OtpService.clearDebugOtp();
        debugPrint('✅ Debug OTP cleared');

        // Step 5: Navigate to dashboard (or shared reel if opened from deep link)
        if (mounted) {
          AppSession.onLoginSuccess(context);

          final pendingLiveId = await DeepLinkService.consumePendingLiveId();
          final pendingPostId = await DeepLinkService.consumePendingPostId();
          if (!mounted) return;
          if (pendingLiveId != null) {
            debugPrint('🚀 Navigating to shared live: $pendingLiveId');
            await AppRouter.openSharedLive(pendingLiveId);
          } else if (pendingPostId != null) {
            debugPrint('🚀 Navigating to shared reel: $pendingPostId');
            AppRouter.openSharedPost(pendingPostId);
          } else {
            debugPrint('🚀 Navigating to social navigation...');
            context.go(AppRoutes.socialNavigation);
          }
          debugPrint('✅ Navigation completed');
        }
      } catch (e) {
        // Error is already handled by error interceptor and shown via snackbar
        if (mounted) {
          setState(() {
            _isVerifying = false;
          });
        }
      }
    }
  }

  /// Account Center "link existing account" resend: re-requests an OTP for
  /// the same phone number via the Account Center's own API.
  Future<void> _resendLinkAccountOtp() async {
    setState(() {
      _isResending = true;
    });

    final phoneNo = _extractPhoneNumber(widget.phoneNumber ?? '');
    final countryCode = _extractCountryCode(widget.phoneNumber ?? '');
    final fullPhoneNo = '$countryCode$phoneNo'.replaceAll('+', '');

    final provider = sl<AccountCenterProvider>();
    final otp = await provider.sendLinkAccountOtp(fullPhoneNo);

    if (!mounted) return;

    if (otp != null || provider.errorMessage == null) {
      _startTimer();
      setState(() {
        _otp = '';
        _otpKey.currentState?.clearOtp();
        _isResending = false;
      });
      if (otp != null && otp.isNotEmpty) {
        _debugOtp = otp;
        _autofillOtp(otp);
      }
    } else {
      setState(() {
        _isResending = false;
      });
      AppSnackbar.showError(
        provider.errorMessage ?? 'Failed to resend OTP',
        context: context,
      );
    }
  }

  /// Account Center "link existing account" verify: proves ownership of the
  /// phone number and links it into the current group. Does NOT switch the
  /// active session — the API only links the account; switching happens
  /// separately from the Account Center screen.
  Future<void> _verifyLinkAccountOtp(String otp) async {
    setState(() {
      _isVerifying = true;
    });

    final phoneNo = _extractPhoneNumber(widget.phoneNumber ?? '');
    final countryCode = _extractCountryCode(widget.phoneNumber ?? '');
    final fullPhoneNo = '$countryCode$phoneNo'.replaceAll('+', '');

    final provider = sl<AccountCenterProvider>();
    final success = await provider.verifyLinkAccountOtp(
      phoneNo: fullPhoneNo,
      otp: otp,
    );

    if (!mounted) return;
    setState(() {
      _isVerifying = false;
    });

    if (success) {
      AppSnackbar.showSuccess(
        'Account linked successfully. You can now switch to it from Account Center.',
        context: context,
      );
      // `go` rather than `pop`: this page was reached via LoginPage, pushed
      // from the Account Center — go straight back there instead of landing
      // on the intermediate LoginPage.
      context.go(AppRoutes.accountCenter);
    } else {
      AppSnackbar.showError(
        provider.errorMessage ?? 'Failed to verify OTP',
        context: context,
      );
    }
  }

  /// Account Center "create a new account" verify: needs both the phone and
  /// email OTP, switches the active session into the newly created
  /// account on success, then continues to the interests step.
  Future<void> _verifyAccountCenterCreateOtp() async {
    if (_otp.length != 4 || _emailOtp.length != 4 || _isVerifying) return;

    setState(() {
      _isVerifying = true;
    });

    final provider = sl<AccountCenterProvider>();
    final phoneNo = provider.pendingUnmaskedPhoneNo ?? widget.phoneNumber ?? '';
    final email = provider.pendingUnmaskedEmail ?? widget.email ?? '';

    final success = await provider.verifyNewAccountOtp(
      phoneNo: phoneNo,
      email: email,
      phoneOtp: _otp,
      emailOtp: _emailOtp,
    );

    if (!mounted) return;
    setState(() {
      _isVerifying = false;
    });

    if (success) {
      provider.clearPendingNewAccount();
      context.go(AppRoutes.accountCenterChooseInterests);
    } else {
      AppSnackbar.showError(
        provider.errorMessage ?? 'Failed to verify OTP',
        context: context,
      );
    }
  }

  /// Extract phone number from formatted string (e.g., "+91 1234567890" -> "1234567890")
  String _extractPhoneNumber(String formattedPhone) {
    // Remove all non-digit characters first
    final digitsOnly = formattedPhone.replaceAll(RegExp(r'[^\d]'), '');

    // Common country codes to remove (1-3 digits)
    // Remove country code if present (US: 1, India: 91, etc.)
    if (digitsOnly.length > 10) {
      // If longer than 10 digits, likely has country code
      // Remove first 1-3 digits (country code)
      return digitsOnly.substring(
        digitsOnly.length > 10 ? digitsOnly.length - 10 : 0,
      );
    }

    // If 10 digits or less, return as is
    return digitsOnly;
  }

  /// Extract country code from formatted string (e.g., "+91 1234567890" -> "+91")
  String _extractCountryCode(String formattedPhone) {
    // Try to find country code pattern (starts with + followed by 1-3 digits)
    final match = RegExp(r'\+(\d{1,3})').firstMatch(formattedPhone);
    if (match != null) {
      return '+${match.group(1)}';
    }
    // Default to +1 if not found
    return '+1';
  }

  Future<bool> _authenticateWithBiometrics() async {
    try {
      // Check if device supports biometric authentication
      final isAvailable = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();

      if (!isAvailable && !isDeviceSupported) {
        // Device doesn't support biometrics, allow to continue
        return true;
      }

      // Get available biometric types
      final availableBiometrics = await _localAuth.getAvailableBiometrics();

      if (availableBiometrics.isEmpty) {
        // No biometrics available, allow to continue
        return true;
      }

      // Authenticate with biometrics
      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Please authenticate to verify your identity',
      );

      return didAuthenticate;
    } on PlatformException catch (e) {
      debugPrint('Biometric authentication error: $e');
      if (e.code == 'NotAvailable' || e.code == 'NotEnrolled') {
        // Biometrics not available or not enrolled, allow to continue
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error during biometric authentication: $e');
      return false;
    }
  }

  void _showPermissionDeniedDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.lightBlack,
          ),
        ),
        content: Text(
          message,
          style: GoogleFonts.poppins(
            fontSize: 14.sp,
            fontWeight: FontWeight.normal,
            color: Colors.black87,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'OK',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.brandRed,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimer(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}s';
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final phoneNumber = widget.phoneNumber ?? '+91 9980677686';

    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom + 16.h,
          ),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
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
                SizedBox(height: 20.h),

                Container(
                  width: 96.w,
                  height: 96.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F0F10),
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  child: Center(
                    child: Image.asset('assets/images/logo_ellipse.webp'),
                  ),
                ),
                SizedBox(height: 18.h),
                // Title
                Text(
                  localizations.otpVerifyYourNumber,
                  style: GoogleFonts.poppins(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 53.h),
                // Description
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.normal,
                      // color: const Color(0xFF202020),
                      color: Colors.white.withValues(alpha: .6),
                    ),
                    children: [
                      TextSpan(
                        text: '${localizations.otpEnterCodeDescription}\n',
                      ),
                      TextSpan(text: '${localizations.otpPhoneNumber} '),
                      TextSpan(
                        text: phoneNumber,
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: .6),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 38.h),
                // OTP display (show if OTP is provided from login response)
                // if (_debugOtp != null)
                //   Container(
                //     margin: EdgeInsets.only(bottom: 20.h),
                //     padding: EdgeInsets.symmetric(
                //       horizontal: 16.w,
                //       vertical: 12.h,
                //     ),
                //     decoration: BoxDecoration(
                //       color: Colors.orange.withOpacity(0.1),
                //       border: Border.all(color: Colors.orange, width: 1.w),
                //       borderRadius: BorderRadius.circular(8.r),
                //     ),
                //     child: Row(
                //       mainAxisAlignment: MainAxisAlignment.center,
                //       children: [
                //         Icon(
                //           Icons.info_outline,
                //           size: 16.w,
                //           color: Colors.orange,
                //         ),
                //         SizedBox(width: 8.w),
                //         Text(
                //           'OTP: ',
                //           style: GoogleFonts.poppins(
                //             fontSize: 12.sp,
                //             fontWeight: FontWeight.w500,
                //             color: Colors.orange.shade800,
                //           ),
                //         ),
                //         Text(
                //           _debugOtp!,
                //           style: GoogleFonts.poppins(
                //             fontSize: 14.sp,
                //             fontWeight: FontWeight.w700,
                //             color: Colors.orange.shade900,
                //             letterSpacing: 2.w,
                //           ),
                //         ),
                //       ],
                //     ),
                //   ),

                // OTP input boxes
                OtpInputWidget(
                  key: _otpKey,
                  onChanged: _onOtpChanged,
                  length: 4,
                ),

                if (widget.accountCenterFlow == 'create') ...[
                  SizedBox(height: 24.h),
                  Text(
                    'Email code',
                    style: GoogleFonts.poppins(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: .6),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  OtpInputWidget(
                    key: _emailOtpKey,
                    onChanged: _onEmailOtpChanged,
                    length: 4,
                  ),
                ],

                SizedBox(height: 30.h),
                // SizedBox(
                //   width: 330.w,
                //   height: 50.h,
                //   child: IgnorePointer(
                //     ignoring: _isVerifying,
                //     child: AnimatedOpacity(
                //       duration: const Duration(milliseconds: 180),
                //       opacity: _isVerifying ? 0.85 : 1,
                //       child: ElevatedButton(
                //         onPressed: (_otp.length != 4)
                //             ? null
                //             : () async {
                //                 if (_isVerifying) return;
                //
                //                 FocusScope.of(context).unfocus();
                //
                //                 await _verifyOtp(_otp);
                //               },
                //         style: ElevatedButton.styleFrom(
                //           backgroundColor: AppColors.brandRed,
                //           foregroundColor: Colors.white,
                //           disabledBackgroundColor: AppColors.brandRed
                //               .withOpacity(0.3),
                //           disabledForegroundColor: Colors.white.withOpacity(
                //             0.5,
                //           ),
                //           elevation: 0,
                //           shadowColor: Colors.transparent,
                //           splashFactory: NoSplash.splashFactory,
                //           shape: RoundedRectangleBorder(
                //             borderRadius: BorderRadius.circular(12.r),
                //           ),
                //         ),
                //         child: AnimatedSwitcher(
                //           duration: const Duration(milliseconds: 220),
                //           child: _isVerifying
                //               ? SizedBox(
                //                   key: const ValueKey('loader'),
                //                   width: 20.w,
                //                   height: 20.h,
                //                   child: ThemedLoader(
                //                     useLightColor: true,
                //                     strokeWidth: 2.w,
                //                   ),
                //                 )
                //               : Text(
                //                   localizations.otpVerifyAndContinue,
                //                   key: const ValueKey('text'),
                //                   style: GoogleFonts.poppins(
                //                     fontSize: 14.sp,
                //                     fontWeight: FontWeight.w600,
                //                     color: Colors.white,
                //                   ),
                //                 ),
                //         ),
                //       ),
                //     ),
                //   ),
                // ),
                SizedBox(
                  width: double.infinity,
                  height: 52.h,
                  child: IgnorePointer(
                    ignoring: _isVerifying,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: _isVerifying ? 0.85 : 1,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16.r),

                          /// Disabled State
                          gradient: !_canSubmitOtp
                              ? const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0xFF315D88),
                                    Color(0xFF6A3F7A),
                                    Color(0xFF7A234A),
                                  ],
                                )
                              /// Enabled State
                              : const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0xFF299FF1),
                                    Color(0xFFB33BC2),
                                    Color(0xFFF9246B),
                                  ],
                                ),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16.r),
                            onTap: (!_canSubmitOtp || _isVerifying)
                                ? null
                                : () async {
                                    FocusScope.of(context).unfocus();
                                    if (widget.accountCenterFlow == 'create') {
                                      await _verifyAccountCenterCreateOtp();
                                    } else {
                                      await _verifyOtp(_otp);
                                    }
                                  },
                            child: Center(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                child: _isVerifying
                                    ? SizedBox(
                                        key: const ValueKey('loader'),
                                        width: 20.w,
                                        height: 20.h,
                                        child: ThemedLoader(
                                          useLightColor: true,
                                          strokeWidth: 2.w,
                                        ),
                                      )
                                    : Row(
                                        key: const ValueKey('text'),
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            localizations.otpVerifyAndContinue,
                                            style: GoogleFonts.poppins(
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                          SizedBox(width: 12.w),
                                          Icon(
                                            Icons.arrow_forward_rounded,
                                            color: Colors.white,
                                            size: 22.sp,
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 20.h),
                Column(
                  children: [
                    if (_isTimerActive) ...[
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '${localizations.otpExpireIn} ',
                              style: GoogleFonts.poppins(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w400,
                                color: Colors.white.withValues(alpha: .6),
                              ),
                            ),
                            TextSpan(
                              text: _formatTimer(_remainingSeconds),
                              style: GoogleFonts.poppins(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else if (widget.accountCenterFlow != 'create') ...[
                      InkWell(
                        onTap: _isResending
                            ? null
                            : () async {
                                await _resendCode();
                              },
                        borderRadius: BorderRadius.circular(20.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 8.h,
                          ),
                          child: _isResending
                              ? SizedBox(
                                  width: 20.w,
                                  height: 20.w,
                                  child: ThemedLoader(
                                    strokeWidth: 2.w,
                                    useLightColor: true,
                                  ),
                                )
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.refresh_rounded,
                                      color: Colors.white,
                                      size: 22.sp,
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      localizations.otpResendCode,
                                      style: GoogleFonts.poppins(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
