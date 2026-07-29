import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/services/deep_link_service.dart';
import 'package:mr_amani_customer_app/core/utils/app_session.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/services/firebase_push_notification_service.dart';
import 'package:mr_amani_customer_app/social_login/social_auth_api_service.dart';
import 'package:mr_amani_customer_app/social_login/social_auth_service.dart';
import 'package:permission_handler/permission_handler.dart';

import '../core/navigation/app_router.dart';
import '../core/navigation/app_routes.dart';

class AuthController extends GetxController {
  final auth = SocialAuthService();
  final api = AuthApiService();

  var isLoading = false.obs;

  /// COMMON LOGIN FUNCTION

  Future<void> _login(Map<String, dynamic>? user, BuildContext context) async {
    print("🟡 STEP 1: _login called");

    if (user == null) {
      print("❌ User null");
      return;
    }

    print("📦 USER DATA => $user");

    // if ((user["email"] ?? "").isEmpty) {
    //   print("❌ Email missing");
    //   if (!Get.isSnackbarOpen) {
    //     Get.snackbar("Error", "Email not available");
    //   }
    //   return;
    // }

    final isTwitter = user["loginType"] == "twitter";

    if (!isTwitter && (user["email"] ?? "").isEmpty) {
      print("❌ Email missing");

      if (!Get.isSnackbarOpen && context.mounted) {
        Get.snackbar("Error", "Email not available");
      }
      return;
    }
    try {
      isLoading.value = true;
      print("⏳ API CALL START");
      final phone = "9${DateTime.now().millisecondsSinceEpoch}".substring(
        0,
        10,
      );

      // final body = {
      //   "firstName": user["firstName"],
      //   "lastName": user["lastName"],
      //   "email": user["email"], // ✅ FIXED
      //   "phoneNo": phone, // ✅ UNIQUE
      //
      //   "RegistrationType": "Individual",
      //   "isAgreeTermsConditions": true,
      //   "role_id": 2,
      //   "status": true,
      // };

      // final body = {
      //   "firstName": user["firstName"],
      //   "lastName": user["lastName"],
      //
      //   /// ✅ EMAIL OPTIONAL
      //   "email": user["email"] ?? "",
      //
      //   /// ✅ TWITTER SUPPORT
      //   "socialId": user["socialId"],
      //   "username": user["username"],
      //   "loginType": user["loginType"],
      //
      //   "phoneNo": phone,
      //   "RegistrationType": "Individual",
      //   "isAgreeTermsConditions": true,
      //   "role_id": 2,
      //   "status": true,
      // };
      final body = {
        "firstName": user["firstName"] ?? "",
        "lastName": user["lastName"] ?? "",
        "email": user["email"] ?? "",

        /// SOCIAL
        "socialId": user["socialId"] ?? "",
        "username": user["username"] ?? "",
        "loginType": user["loginType"] ?? "",

        "phoneNo": phone,
        "RegistrationType": "Individual",
        "isAgreeTermsConditions": true,
        "role_id": 2,
        "status": true,
      };

      print("📤 REQUEST BODY => $body");
      print("📤 REQUEST BODY => $body");

      final res = await api.socialLogin(body);

      print("📥 RESPONSE => ${res.data}");

      if (res.data["success"] != true) {
        print("❌ API FAILED => ${res.data}");
        if (!Get.isSnackbarOpen) {
          Get.snackbar("Error", res.data["message"] ?? "Login failed");
        }
        return;
      }

      final data = res.data["data"];

      print("✅ LOGIN SUCCESS");

      /// ================= SAVE TOKENS =================
      // await TokenStorage.saveAccessToken(data["accessToken"]);
      // await TokenStorage.saveRefreshToken(data["refreshToken"]);
      final accessToken = data["accessToken"];
      final refreshToken = data["refreshToken"];

      if (accessToken != null) {
        await TokenStorage.saveAccessToken(accessToken);
        await FirebasePushNotificationService.instance.registerCurrentToken();
        print("🔐 ACCESS TOKEN SAVED");
      }

      if (refreshToken != null) {
        await TokenStorage.saveRefreshToken(refreshToken);
        print("🔐 REFRESH TOKEN SAVED");
      }

      /// 👉 VERIFY TOKENS
      final savedAccessToken = await TokenStorage.getAccessToken();
      final savedRefreshToken = await TokenStorage.getRefreshToken();

      print("📦 STORED ACCESS TOKEN => $savedAccessToken");
      print("📦 STORED REFRESH TOKEN => $savedRefreshToken");
      print("🔐 ACCESS TOKEN SAVED");
      print("🔐 REFRESH TOKEN SAVED");

      /// ================= SAVE IDS =================
      final userData = data["user"];

      final userId = userData?["_id"]?.toString();
      final mongoId = userData?["_id"]?.toString();

      if (userId != null) {
        await TokenStorage.saveUserId(userId);
        print("✅ userId saved => $userId");
      }

      if (mongoId != null) {
        await TokenStorage.saveMongoUserId(mongoId);
        print("✅ mongoId saved => $mongoId");
      }
      final savedUserId = await TokenStorage.getUserId();
      final savedMongoId = await TokenStorage.getMongoUserId();

      print("📦 STORED userId => $savedUserId");
      print("📦 STORED mongoId => $savedMongoId");

      print("📷 Camera permission...");
      await Permission.camera.request();

      print("🎤 Mic permission...");
      await Permission.microphone.request();

      /// ================= BIOMETRIC =================
      print("🔐 Biometric auth...");
      // optional: reuse your OTP screen method if needed

      /// ================= NAVIGATION =================
      print("🚀 Navigating to home");

      // Get.offAllNamed("/socialNavigation");

      // final pendingPostId = await DeepLinkService.consumePendingPostId();
      //
      // if (pendingPostId != null) {
      //   print('🚀 Navigating to shared reel: $pendingPostId');
      //   Get.context?.go('${AppRoutes.socialNavigation}?tab=0&pendingPostId=$pendingPostId');
      // } else {
      //   print('🚀 Navigating to social navigation...');
      //   Get.context?.go(AppRoutes.socialNavigation);
      // }

      AppSession.onLoginSuccess(context);

      final pendingLiveId = await DeepLinkService.consumePendingLiveId();
      final pendingPostId = await DeepLinkService.consumePendingPostId();

      if (pendingLiveId != null) {
        print('🚀 Navigating to shared live: $pendingLiveId');
        await AppRouter.openSharedLive(pendingLiveId);
      } else if (pendingPostId != null) {
        print('🚀 Navigating to shared reel: $pendingPostId');
        AppRouter.openSharedPost(pendingPostId);
      } else {
        print('🚀 Navigating to social navigation...');
        context.go(AppRoutes.socialNavigation);
      }

      print("✅ Navigation completed");

      print("✅ Navigation completed");
    } catch (e, stack) {
      print("❌ LOGIN ERROR => $e");
      print("❌ STACK => $stack");

      if (e is DioException) {
        print("❌ SERVER => ${e.response?.data}");
      }

      if (!Get.isSnackbarOpen) {
        Get.snackbar("Error", "Login failed");
      }
    } finally {
      isLoading.value = false;
      print("🟢 LOADING END");
    }
  }

  /// BUTTON CALLS

  // Future<void> googleLogin() async => _login(await auth.google());
  Future<void> googleLogin(BuildContext context) async {
    try {
      print("🚀 GOOGLE LOGIN CLICKED");

      final user = await auth.google();

      print("📦 GOOGLE USER => $user");

      if (user == null) {
        print("❌ Google login cancelled");
        return;
      }

      await _login(user, context);

      print("🎉 GOOGLE LOGIN FLOW COMPLETE");
    } on GoogleSignInConfigException catch (e) {
      print("❌ GOOGLE CONFIG ERROR => $e");
      if (!Get.isSnackbarOpen && context.mounted) {
        Get.snackbar(
          'Google Sign-In',
          e.message,
          duration: const Duration(seconds: 6),
        );
      }
    } on GoogleSignInException catch (e) {
      print("❌ GOOGLE LOGIN ERROR => $e");
      if (!Get.isSnackbarOpen && context.mounted) {
        Get.snackbar('Error', e.description ?? 'Google sign-in failed');
      }
    } catch (e, stack) {
      print("❌ GOOGLE LOGIN ERROR => $e");
      print("❌ STACK => $stack");
      if (!Get.isSnackbarOpen && context.mounted) {
        Get.snackbar('Error', 'Google login failed');
      }
    }
  }

  Future<void> facebookLogin(BuildContext context) async {
    try {
      print("🚀 FACEBOOK LOGIN CLICKED");

      final user = await auth.facebook();

      print("📦 FACEBOOK USER => $user");

      /// ❌ अगर user null (cancel / fail)
      if (user == null) {
        print("⚠️ Facebook login cancelled or failed");
        return;
      }

      /// ❌ email missing case
      if ((user["email"] ?? "").isEmpty) {
        print("❌ Facebook email missing");

        if (!Get.isSnackbarOpen && context.mounted) {
          Get.snackbar("Error", "Facebook email not available");
        }
        return;
      }

      /// ✅ proceed login
      await _login(user, context);

      print("🎉 FACEBOOK LOGIN FLOW COMPLETE");
    } catch (e, stack) {
      print("❌ FACEBOOK LOGIN ERROR => $e");
      print("❌ STACK => $stack");

      if (!Get.isSnackbarOpen && context.mounted) {
        Get.snackbar("Error", "Facebook login failed");
      }
    }
  }

  Future<void> twitterLogin(BuildContext context) async {
    try {
      print("🚀 CONTROLLER: Twitter login clicked");

      final user = await auth.twitterLogin();

      print("📦 CONTROLLER: user => $user");

      if (user == null) {
        print("⚠️ User null");
        return;
      }

      await _login(user, context);

      print("🎉 LOGIN SUCCESS");
    } catch (e, stack) {
      print("❌ CONTROLLER ERROR => $e");
      print("❌ STACK => $stack");
    }
  }

  // Future<void> appleLogin() async => _login(await auth.apple());
}
