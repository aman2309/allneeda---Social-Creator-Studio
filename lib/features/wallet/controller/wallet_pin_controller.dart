import 'dart:async';

import 'package:flutter/material.dart';

import '../models/wallet_pin_create_model.dart';
import '../models/wallet_pin_otp_send_model.dart';
import '../models/wallet_pin_otp_verify_model.dart';
import '../models/wallet_pin_status_model.dart';
import '../repository/wallet_repository.dart';

enum WalletPinFlowMode {
  setup,
  reset,
}

class WalletPinController extends ChangeNotifier {
  WalletPinController(this._repository);

  final WalletRepository _repository;

  Timer? _otpTimer;

  bool _disposed = false;

  // =========================================================
  // PIN STATUS
  // =========================================================

  bool isPinSet = false;

  bool isCheckingPinStatus = false;

  String? pinStatusError;

  // =========================================================
  // FLOW
  // =========================================================

  WalletPinFlowMode flowMode =
      WalletPinFlowMode.setup;

  bool get isSetupFlow =>
      flowMode == WalletPinFlowMode.setup;

  bool get isResetFlow =>
      flowMode == WalletPinFlowMode.reset;

  // =========================================================
  // OTP CHANNEL
  // =========================================================

  String selectedChannel = "phone";

  bool get isEmailChannel =>
      selectedChannel == "email";

  bool get isPhoneChannel =>
      selectedChannel == "phone";

  // =========================================================
  // OTP
  // =========================================================

  bool isSendingOtp = false;

  bool isVerifyingOtp = false;

  bool otpSent = false;

  bool otpVerified = false;

  int? otpId;

  String maskedDestination = "";

  String? devCode;

  int expiresInSeconds = 0;

  int remainingSeconds = 0;

  String? otpError;

  // =========================================================
  // PIN
  // =========================================================

  String enteredPin = "";

  String confirmPin = "";

  bool isPinVisible = false;

  bool isConfirmPinVisible = false;

  bool isCreatingPin = false;

  String? pinError;

  // =========================================================
  // CREATE RESULT
  // =========================================================

  WalletPinCreateModel? createPinResponse;

  // =========================================================
  // GETTERS
  // =========================================================

  bool get isOtpTimerRunning =>
      remainingSeconds > 0;

  bool get canSendOtp =>
      !isSendingOtp;

  bool get canVerifyOtp =>
      otpSent &&
          otpId != null &&
          !isVerifyingOtp &&
          otpCode.length == 6 &&
          remainingSeconds > 0;

  bool get canCreatePin =>
      otpVerified &&
          enteredPin.length == 4 &&
          confirmPin.length == 4 &&
          enteredPin == confirmPin &&
          !isCreatingPin;

  String get otpCode => _otpController.text;

  // =========================================================
  // INTERNAL OTP CONTROLLER
  // =========================================================

  final TextEditingController _otpController =
  TextEditingController();

  TextEditingController get otpController =>
      _otpController;


  // =========================================================
  // UPDATE PIN
  // =========================================================

  String currentPin = "";
  String newPin = "";
  String confirmNewPin = "";

  bool isCurrentPinVisible = false;
  bool isNewPinVisible = false;
  bool isConfirmNewPinVisible = false;

  bool isUpdatingPin = false;

  String? updatePinError;

  bool get canUpdatePin =>
      currentPin.length == 4 &&
          newPin.length == 4 &&
          confirmNewPin.length == 4 &&
          newPin == confirmNewPin &&
          !isUpdatingPin;
  void updateCurrentPin(String value) {
    String digits = value.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    if (digits.length > 4) {
      digits = digits.substring(0, 4);
    }

    currentPin = digits;
    updatePinError = null;

    _safeNotify();
  }

  void updateNewPin(String value) {
    String digits = value.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    if (digits.length > 4) {
      digits = digits.substring(0, 4);
    }

    newPin = digits;
    updatePinError = null;

    _safeNotify();
  }

  void updateConfirmNewPin(String value) {
    String digits = value.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    if (digits.length > 4) {
      digits = digits.substring(0, 4);
    }

    confirmNewPin = digits;
    updatePinError = null;

    _safeNotify();
  }

  void toggleCurrentPinVisibility() {
    isCurrentPinVisible = !isCurrentPinVisible;
    _safeNotify();
  }

  void toggleNewPinVisibility() {
    isNewPinVisible = !isNewPinVisible;
    _safeNotify();
  }

  void toggleConfirmNewPinVisibility() {
    isConfirmNewPinVisible = !isConfirmNewPinVisible;
    _safeNotify();
  }

  bool validateUpdatePin() {
    updatePinError = null;

    if (currentPin.length != 4) {
      updatePinError = "Current PIN must be 4 digits.";
      _safeNotify();
      return false;
    }

    if (newPin.length != 4) {
      updatePinError = "New PIN must be 4 digits.";
      _safeNotify();
      return false;
    }

    if (confirmNewPin.length != 4) {
      updatePinError = "Please confirm your new PIN.";
      _safeNotify();
      return false;
    }

    if (newPin != confirmNewPin) {
      updatePinError = "PIN and confirm PIN do not match.";
      _safeNotify();
      return false;
    }

    if (currentPin == newPin) {
      updatePinError =
      "New PIN must be different from your current PIN.";
      _safeNotify();
      return false;
    }

    return true;
  }

  Future<bool> updatePin() async {
    if (!validateUpdatePin()) {
      return false;
    }

    if (isUpdatingPin) {
      return false;
    }

    isUpdatingPin = true;
    updatePinError = null;

    _safeNotify();

    try {
      final result = await _repository.updateWalletPin(
        currentPin: currentPin,
        newPin: newPin,
        confirmNewPin: confirmNewPin,
      );

      final bool success =
          result["success"] == true;

      if (!success) {
        updatePinError =
            result["message"]?.toString() ??
                "Unable to update PIN.";
        return false;
      }

      debugPrint(
        "========================================",
      );
      debugPrint(
        "🔐 WALLET PIN UPDATED SUCCESSFULLY",
      );
      debugPrint(
        "========================================",
      );

      return true;
    } catch (e, stackTrace) {
      updatePinError = _extractErrorMessage(e);

      debugPrint(
        "Wallet PIN Update Error: $e",
      );

      debugPrint(
        "Wallet PIN Update StackTrace: $stackTrace",
      );

      return false;
    } finally {
      isUpdatingPin = false;
      _safeNotify();
    }
  }

  void clearUpdatePinData() {
    currentPin = "";
    newPin = "";
    confirmNewPin = "";

    isCurrentPinVisible = false;
    isNewPinVisible = false;
    isConfirmNewPinVisible = false;

    isUpdatingPin = false;
    updatePinError = null;

    _safeNotify();
  }

  // =========================================================
  // SET FLOW
  // =========================================================

  void startSetupFlow() {
    flowMode = WalletPinFlowMode.setup;

    clearOtpData();
    clearPinData();

    pinStatusError = null;
    pinError = null;

    _safeNotify();
  }

  void startResetFlow() {
    flowMode = WalletPinFlowMode.reset;

    clearOtpData();
    clearPinData();

    pinStatusError = null;
    pinError = null;

    _safeNotify();
  }

  void setFlowMode(
      WalletPinFlowMode mode,
      ) {
    flowMode = mode;

    clearOtpData();
    clearPinData();

    _safeNotify();
  }

  // =========================================================
  // PIN STATUS API
  // =========================================================

  Future<bool> loadPinStatus() async {
    if (isCheckingPinStatus) {
      return isPinSet;
    }

    isCheckingPinStatus = true;
    pinStatusError = null;

    _safeNotify();

    try {
      final WalletPinStatusModel result =
      await _repository.getWalletPinStatus();

      isPinSet = result.isPinSet;

      debugPrint(
        "Wallet PIN Status Loaded | "
            "isPinSet=$isPinSet",
      );

      return true;
    } catch (e, stackTrace) {
      pinStatusError =
          _extractErrorMessage(e);

      debugPrint(
        "Wallet PIN Status Error: $e",
      );

      debugPrint(
        "Wallet PIN Status StackTrace: $stackTrace",
      );

      return false;
    } finally {
      isCheckingPinStatus = false;

      _safeNotify();
    }
  }

  // =========================================================
  // CHANNEL
  // =========================================================

  void selectChannel(String channel) {
    if (channel != "phone" &&
        channel != "email") {
      return;
    }

    selectedChannel = channel;

    otpError = null;

    _safeNotify();
  }

  void selectPhoneChannel() {
    selectChannel("phone");
  }

  void selectEmailChannel() {
    selectChannel("email");
  }

  // =========================================================
  // SEND OTP
  // =========================================================

  Future<bool> sendOtp({
    String? channel,
  }) async {
    final String requestChannel =
        channel ?? selectedChannel;

    if (requestChannel != "phone" &&
        requestChannel != "email") {
      otpError =
      "Please select a valid verification method.";

      _safeNotify();

      return false;
    }

    selectedChannel = requestChannel;

    if (isSendingOtp) {
      return false;
    }

    isSendingOtp = true;

    otpError = null;

    otpVerified = false;

    _safeNotify();

    try {
      final WalletPinOtpSendModel result =
      await _repository.sendWalletPinOtp(
        channel: requestChannel,
      );

      otpId = result.otpId;

      maskedDestination =
          result.maskedDestination;

      expiresInSeconds =
          result.expiresInSeconds;

      remainingSeconds =
          result.expiresInSeconds;

      devCode = result.devCode;

      otpSent = true;

      otpVerified = false;

      _otpController.clear();

      _startOtpTimer();

      debugPrint(
        "Wallet PIN OTP Sent | "
            "channel=$requestChannel | "
            "otpId=$otpId | "
            "expiresIn=$expiresInSeconds",
      );

      return true;
    } catch (e, stackTrace) {
      otpSent = false;

      otpError =
          _extractErrorMessage(e);

      debugPrint(
        "Wallet PIN Send OTP Error: $e",
      );

      debugPrint(
        "Wallet PIN Send OTP StackTrace: $stackTrace",
      );

      return false;
    } finally {
      isSendingOtp = false;

      _safeNotify();
    }
  }

  // =========================================================
  // RESEND OTP
  // =========================================================

  Future<bool> resendOtp() async {
    if (isSendingOtp) {
      return false;
    }

    return sendOtp(
      channel: selectedChannel,
    );
  }

  // =========================================================
  // OTP INPUT
  // =========================================================

  void updateOtp(String value) {
    final String digits =
    value.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    if (digits.length > 6) {
      _otpController.text =
          digits.substring(0, 6);

      _otpController.selection =
          TextSelection.fromPosition(
            TextPosition(
              offset: _otpController.text.length,
            ),
          );
    } else {
      _otpController.value =
          TextEditingValue(
            text: digits,
            selection:
            TextSelection.collapsed(
              offset: digits.length,
            ),
          );
    }

    otpError = null;

    _safeNotify();
  }

  // =========================================================
  // VERIFY OTP
  // =========================================================

  Future<bool> verifyOtp() async {
    if (otpId == null) {
      otpError =
      "Verification session not found.";

      _safeNotify();

      return false;
    }

    if (otpCode.length != 6) {
      otpError =
      "Please enter a valid 6 digit verification code.";

      _safeNotify();

      return false;
    }

    if (remainingSeconds <= 0) {
      otpError =
      "Verification code has expired. Please request a new code.";

      _safeNotify();

      return false;
    }

    if (isVerifyingOtp) {
      return false;
    }

    isVerifyingOtp = true;

    otpError = null;

    _safeNotify();

    try {
      final WalletPinOtpVerifyModel result =
      await _repository.verifyWalletPinOtp(
        otpId: otpId!,
        code: otpCode,
      );

      if (!result.verified) {
        otpVerified = false;

        otpError =
        "Verification failed. Please try again.";

        return false;
      }

      otpVerified = true;

      _stopOtpTimer();

      debugPrint(
        "Wallet PIN OTP Verified | "
            "otpId=${result.otpId}",
      );

      return true;
    } catch (e, stackTrace) {
      otpVerified = false;

      otpError =
          _extractErrorMessage(e);

      debugPrint(
        "Wallet PIN Verify OTP Error: $e",
      );

      debugPrint(
        "Wallet PIN Verify OTP StackTrace: $stackTrace",
      );

      return false;
    } finally {
      isVerifyingOtp = false;

      _safeNotify();
    }
  }

  // =========================================================
  // PIN INPUT
  // =========================================================

  void updateEnteredPin(String value) {
    String digits =
    value.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    if (digits.length > 4) {
      digits = digits.substring(0, 4);
    }

    enteredPin = digits;

    pinError = null;

    _safeNotify();
  }

  void updateConfirmPin(String value) {
    String digits =
    value.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    if (digits.length > 4) {
      digits = digits.substring(0, 4);
    }

    confirmPin = digits;

    pinError = null;

    _safeNotify();
  }

  void togglePinVisibility() {
    isPinVisible = !isPinVisible;

    _safeNotify();
  }

  void toggleConfirmPinVisibility() {
    isConfirmPinVisible =
    !isConfirmPinVisible;

    _safeNotify();
  }

  // =========================================================
  // CREATE PIN VALIDATION
  // =========================================================

  bool validatePin() {
    pinError = null;

    if (!otpVerified) {
      pinError =
      "Please verify your account first.";

      _safeNotify();

      return false;
    }

    if (enteredPin.length != 4) {
      pinError =
      "PIN must be 4 digits.";

      _safeNotify();

      return false;
    }

    if (confirmPin.length != 4) {
      pinError =
      "Please confirm your 4 digit PIN.";

      _safeNotify();

      return false;
    }

    if (enteredPin != confirmPin) {
      pinError =
      "PIN and confirm PIN do not match.";

      _safeNotify();

      return false;
    }

    return true;
  }

  // =========================================================
  // CREATE PIN API
  // =========================================================

  Future<bool> createPin() async {
    if (!validatePin()) {
      return false;
    }

    if (otpId == null) {
      pinError =
      "Verification session not found.";

      _safeNotify();

      return false;
    }

    if (isCreatingPin) {
      return false;
    }

    isCreatingPin = true;

    pinError = null;

    _safeNotify();

    try {
      final WalletPinCreateModel result =
      await _repository.createWalletPin(
        otpId: otpId!,
        pin: enteredPin,
        confirmPin: confirmPin,
      );

      createPinResponse = result;

      if (!result.isPinSet) {
        pinError =
        "PIN setup could not be completed.";

        return false;
      }

      isPinSet = true;

      debugPrint(
        "Wallet PIN Created Successfully | "
            "isPinSet=${result.isPinSet}",
      );

      return true;
    } catch (e, stackTrace) {
      pinError =
          _extractErrorMessage(e);

      debugPrint(
        "Wallet PIN Create Error: $e",
      );

      debugPrint(
        "Wallet PIN Create StackTrace: $stackTrace",
      );

      return false;
    } finally {
      isCreatingPin = false;

      _safeNotify();
    }
  }

  // =========================================================
  // OTP TIMER
  // =========================================================

  void _startOtpTimer() {
    _otpTimer?.cancel();

    _otpTimer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if (_disposed) {
          timer.cancel();
          return;
        }

        if (remainingSeconds <= 0) {
          timer.cancel();

          _safeNotify();

          return;
        }

        remainingSeconds--;

        _safeNotify();
      },
    );
  }

  void _stopOtpTimer() {
    _otpTimer?.cancel();

    _otpTimer = null;
  }

  // =========================================================
  // TIMER DISPLAY
  // =========================================================

  String get formattedRemainingTime {
    final int minutes =
        remainingSeconds ~/ 60;

    final int seconds =
        remainingSeconds % 60;

    return "$minutes:"
        "${seconds.toString().padLeft(2, '0')}";
  }

  // =========================================================
  // CLEAR OTP
  // =========================================================

  void clearOtpData() {
    _stopOtpTimer();

    otpSent = false;

    otpVerified = false;

    otpId = null;

    maskedDestination = "";

    devCode = null;

    expiresInSeconds = 0;

    remainingSeconds = 0;

    otpError = null;

    _otpController.clear();
  }

  // =========================================================
  // CLEAR PIN
  // =========================================================

  void clearPinData() {
    enteredPin = "";

    confirmPin = "";

    isPinVisible = false;

    isConfirmPinVisible = false;

    isCreatingPin = false;

    pinError = null;

    createPinResponse = null;
  }

  // =========================================================
  // COMPLETE FLOW RESET
  // =========================================================

  void resetFlow() {
    _stopOtpTimer();

    flowMode =
        WalletPinFlowMode.setup;

    selectedChannel = "phone";

    isPinSet = false;

    isCheckingPinStatus = false;

    pinStatusError = null;

    clearOtpData();

    clearPinData();

    _safeNotify();
  }

  // =========================================================
  // ERROR MESSAGE
  // =========================================================

  String _extractErrorMessage(
      dynamic error,
      ) {
    try {
      final dynamic response =
          error.response;

      if (response != null) {
        final dynamic data =
            response.data;

        if (data is Map) {
          final dynamic message =
          data["message"];

          if (message != null &&
              message.toString().trim().isNotEmpty) {
            return message.toString();
          }
        }
      }
    } catch (_) {}

    final String message =
    error.toString();

    if (message.trim().isEmpty) {
      return "Something went wrong. Please try again.";
    }

    return message;
  }

  // =========================================================
  // SAFE NOTIFY
  // =========================================================

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void dispose() {
    _disposed = true;

    _otpTimer?.cancel();

    _otpTimer = null;

    _otpController.dispose();

    super.dispose();
  }
}