import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:twitter_login/twitter_login.dart';

import '../core/constants/app_constants.dart';

/// Thrown when Google Sign-In fails due to Firebase / SHA-1 misconfiguration.
class GoogleSignInConfigException implements Exception {
  GoogleSignInConfigException(this.message);

  final String message;

  @override
  String toString() => message;
}

class SocialAuthService {
  static bool _googleSignInInitialized = false;
  static Future<void>? _googleSignInInitFuture;

  /// GoogleSignIn.initialize() must run exactly once per app lifecycle.
  static Future<void> ensureGoogleSignInInitialized() {
    if (_googleSignInInitialized) {
      return Future<void>.value();
    }
    _googleSignInInitFuture ??= GoogleSignIn.instance
        .initialize(serverClientId: AppConstants.googleWebClientId)
        .then((_) {
          _googleSignInInitialized = true;
        });
    return _googleSignInInitFuture!;
  }

  /// Debug SHA-1 for this machine — must be added in Firebase for `com.amani.group`.
  static const String debugSha1 =
      'A8:2A:DA:AC:A5:E2:4D:66:56:0A:79:DD:F7:2E:D7:1C:1A:18:D4:DC';

  static String get _configHelpMessage =>
      'Google sign-in failed after choosing an account. '
      'Add debug SHA-1 $debugSha1 to Firebase project allneeda-3bbbf '
      '(package com.amani.group), download a new google-services.json, '
      'then rebuild the app.';

  /// ================= GOOGLE =================
  Future<Map<String, dynamic>?> google() async {
    await ensureGoogleSignInInitialized();

    final GoogleSignIn signIn = GoogleSignIn.instance;

    try {
      final GoogleSignInAccount user = await signIn.authenticate(
        scopeHint: const <String>['email', 'profile'],
      );

      final name = user.displayName?.split(' ') ?? [];

      // return {
      //   'firstName': name.isNotEmpty ? name.first : '',
      //   'lastName': name.length > 1 ? name.last : '',
      //   'email': user.email,
      // };
      return {
        'firstName': name.isNotEmpty ? name.first : '',
        'lastName': name.length > 1 ? name.sublist(1).join(' ') : '',
        'email': user.email,

        /// SOCIAL
        'socialId': user.id,
        'username': user.email.split('@').first,
        'loginType': 'google',
      };
    } on GoogleSignInException catch (e, stack) {
      debugPrint(
        'GoogleSignInException: code=${e.code} '
        'description=${e.description} details=${e.details}',
      );
      debugPrintStack(stackTrace: stack);

      if (e.code == GoogleSignInExceptionCode.canceled) {
        // Android Credential Manager often reports SHA/config errors as "canceled".
        throw GoogleSignInConfigException(_configHelpMessage);
      }
      rethrow;
    }
  }

  /// ================= FACEBOOK =================
  Future<Map<String, dynamic>?> facebook() async {
    try {
      print("🚀 FACEBOOK LOGIN START");

      final result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );

      print("📌 FB STATUS => ${result.status}");
      print("📌 FB TOKEN => ${result.accessToken}");
      print("📌 FB ERROR => ${result.message}");

      /// ❌ USER CANCEL
      if (result.status == LoginStatus.cancelled) {
        print("⚠️ Facebook login cancelled by user");
        return null;
      }

      /// ❌ FAILED
      if (result.status == LoginStatus.failed) {
        print("❌ Facebook login failed => ${result.message}");
        throw Exception("Facebook login failed: ${result.message}");
      }

      /// ❌ NOT SUCCESS
      if (result.status != LoginStatus.success) {
        print("❌ Facebook unknown status");
        throw Exception("Facebook login failed (unknown)");
      }

      print("✅ FACEBOOK LOGIN SUCCESS");

      /// 🔥 GET USER DATA
      // final data = await FacebookAuth.instance.getUserData(
      //   fields: "name,email",
      // );
      final data = await FacebookAuth.instance.getUserData(
        fields: "id,name,email",
      );

      print("📦 FB USER DATA => $data");

      final name = (data["name"] ?? "").split(" ");

      // return {
      //   "firstName": name.isNotEmpty ? name.first : "",
      //   "lastName": name.length > 1 ? name.last : "",
      //   "email": data["email"] ?? "",
      // };
      return {
        "firstName": name.isNotEmpty ? name.first : "",
        "lastName": name.length > 1 ? name.sublist(1).join(" ") : "",
        "email": data["email"] ?? "",

        /// SOCIAL
        "socialId": data["id"]?.toString() ?? "",
        "username": (data["email"] ?? "").isNotEmpty
            ? data["email"].toString().split("@").first
            : "fb_${data["id"]}",

        "loginType": "facebook",
      };
    } catch (e, stack) {
      print("❌ FACEBOOK FINAL ERROR => $e");
      print("❌ STACK => $stack");
      rethrow;
    }
  }

  // / ================= TWITTER =================
  // Future<Map<String, dynamic>?> twitterLogin() async {
  //   try {
  //     print("🚀 TWITTER LOGIN START");
  //
  //     final dio = Dio();
  //
  //     const generateAuthUrlApi =
  //         "https://api-dev.allneeda.com/api/api/v2/crossPosting/generateTwitterAuthUrl";
  //
  //     const verifyApi =
  //         "https://api-dev.allneeda.com/api/api/v2/crossPosting/verifyTwitterToken";
  //
  //     /// ================= STEP 1: GET AUTH URL =================
  //     final response = await dio.get(generateAuthUrlApi);
  //
  //     print("📦 AUTH RESPONSE => ${response.data}");
  //
  //     final data = response.data;
  //
  //     String? authUrl;
  //
  //     if (data["authUrl"] != null) {
  //       authUrl = data["authUrl"];
  //     } else if (data["message"] is Map) {
  //       authUrl = data["message"]["authUrl"];
  //     }
  //
  //     if (authUrl == null || authUrl.isEmpty) {
  //       throw Exception("Auth URL missing");
  //     }
  //
  //     print("🌍 OPENING TWITTER");
  //
  //     /// ================= STEP 2: OPEN WEB =================
  //     final result = await FlutterWebAuth2.authenticate(
  //       url: authUrl,
  //       callbackUrlScheme: "allneeda",
  //     );
  //
  //     print("🔁 CALLBACK => $result");
  //
  //     final uri = Uri.parse(result);
  //
  //     final code = uri.queryParameters["code"];
  //     final accessToken = uri.queryParameters["accessToken"];
  //
  //     print("📌 code => $code");
  //     print("📌 accessToken => $accessToken");
  //
  //     if (code == null && accessToken == null) {
  //       throw Exception("Twitter auth failed");
  //     }
  //
  //     /// ================= STEP 3: VERIFY =================
  //     final verifyResponse = await dio.post(
  //       verifyApi,
  //       data: {
  //         "code": code,
  //         "accessToken": accessToken,
  //       },
  //     );
  //
  //     print("✅ VERIFY RESPONSE => ${verifyResponse.data}");
  //
  //     final resData = verifyResponse.data;
  //
  //     if (resData["success"] != true) {
  //       throw Exception(resData["message"]);
  //     }
  //
  //     /// ================= SAFE PARSING =================
  //     Map<String, dynamic>? user;
  //
  //     if (resData["message"] is Map &&
  //         resData["message"]["data"] != null) {
  //       user = resData["message"]["data"];
  //     } else {
  //       throw Exception("Invalid Twitter response structure");
  //     }
  //
  //     print("✅ Parsed User => $user");
  //
  //     /// ================= NAME SPLIT SAFE =================
  //     final fullName = user!["name"]?.toString() ?? "";
  //     final nameParts = fullName.split(" ");
  //
  //     final firstName = nameParts.isNotEmpty ? nameParts.first : "";
  //     final lastName = nameParts.length > 1 ? nameParts.last : "";
  //
  //     /// ================= RETURN =================
  //     return {
  //       "firstName": firstName,
  //       "lastName": lastName,
  //       "email": "", // Twitter usually email nahi deta
  //       /// ✅ MUST ADD
  //       "socialId": user["id"]?.toString() ?? "",
  //       "username": user["username"]?.toString(),
  //       "loginType": "twitter",
  //       "phoneNo": "",
  //
  //     };
  //
  //   } catch (e, stack) {
  //     print("❌ TWITTER LOGIN ERROR => $e");
  //     print("❌ STACK => $stack");
  //     rethrow;
  //   }
  // }

  /// ================= TWITTER =================
  // Future<Map<String, dynamic>?> twitterLogin() async {
  //   try {
  //     print("🚀 TWITTER LOGIN START");
  //
  //     final dio = Dio();
  //
  //     const generateAuthUrlApi =
  //         "https://api-dev.allneeda.com/api/api/v2/crossPosting/generateTwitterAuthUrl";
  //
  //     const verifyApi =
  //         "https://api-dev.allneeda.com/api/api/v2/crossPosting/verifyTwitterToken";
  //
  //     /// ================= STEP 1: GET AUTH URL =================
  //     final response = await dio.get(generateAuthUrlApi);
  //
  //     print("📦 AUTH RESPONSE => ${response.data}");
  //
  //     final data = response.data;
  //
  //     String? authUrl;
  //
  //     if (data["authUrl"] != null) {
  //       authUrl = data["authUrl"];
  //     } else if (data["message"] is Map) {
  //       authUrl = data["message"]["authUrl"];
  //     }
  //
  //     if (authUrl == null || authUrl.isEmpty) {
  //       throw Exception("Auth URL missing");
  //     }
  //
  //     print("🌍 OPENING TWITTER");
  //
  //     /// ================= STEP 2: OPEN WEB =================
  //     final result = await FlutterWebAuth2.authenticate(
  //       url: authUrl,
  //       callbackUrlScheme: "allneeda",
  //     );
  //
  //     print("🔁 CALLBACK => $result");
  //
  //     final uri = Uri.parse(result);
  //
  //     final code = uri.queryParameters["code"];
  //     final accessToken = uri.queryParameters["accessToken"];
  //
  //     print("📌 code => $code");
  //     print("📌 accessToken => $accessToken");
  //
  //     if (code == null && accessToken == null) {
  //       throw Exception("Twitter auth failed");
  //     }
  //
  //     /// ================= STEP 3: VERIFY =================
  //     final verifyResponse = await dio.post(
  //       verifyApi,
  //       data: {
  //         "code": code,
  //         "accessToken": accessToken,
  //       },
  //     );
  //
  //     print("✅ VERIFY RESPONSE => ${verifyResponse.data}");
  //
  //     final resData = verifyResponse.data;
  //
  //     if (resData["success"] != true) {
  //       throw Exception(resData["message"]);
  //     }
  //
  //     /// ================= SAFE PARSING =================
  //     Map<String, dynamic>? user;
  //
  //     if (resData["message"] is Map &&
  //         resData["message"]["data"] != null) {
  //       user = resData["message"]["data"];
  //     } else {
  //       throw Exception("Invalid Twitter response structure");
  //     }
  //
  //     print("✅ Parsed User => $user");
  //
  //     /// ================= NAME SPLIT SAFE =================
  //     final fullName = user!["name"]?.toString() ?? "";
  //     final nameParts = fullName.split(" ");
  //
  //     final firstName = nameParts.isNotEmpty ? nameParts.first : "";
  //     final lastName = nameParts.length > 1 ? nameParts.last : "";
  //
  //     /// ================= RETURN =================
  //     return {
  //       "firstName": firstName,
  //       "lastName": lastName,
  //       "email": "", // Twitter usually email nahi deta
  //       /// ✅ MUST ADD
  //       "socialId": user["id"]?.toString(),
  //       "username": user["username"]?.toString(),
  //       "loginType": "twitter",
  //       "phoneNo": "",
  //
  //     };
  //
  //   } catch (e, stack) {
  //     print("❌ TWITTER LOGIN ERROR => $e");
  //     print("❌ STACK => $stack");
  //     rethrow;
  //   }
  // }

  Future<Map<String, dynamic>?> twitterLogin() async {
    try {
      final twitterLogin = TwitterLogin(
        apiKey: "KDAduNkoeqRTJkcuOtv1ECG3U",
        apiSecretKey: "l0SBS5cw96DEFeaVytYyKbIsXapQGjTM6WEbUVLI1B7rR6fcPc",
        redirectURI: 'allneeda://callback',
      );

      final authResult = await twitterLogin.login();

      if (authResult.status != TwitterLoginStatus.loggedIn) {
        return null;
      }

      final user = authResult.user;

      if (user == null) {
        throw Exception('Twitter user not found');
      }

      final parts = (user.name ?? '').split(' ');

      return {
        "firstName": parts.isNotEmpty ? parts.first : "",
        "lastName": parts.length > 1 ? parts.sublist(1).join(' ') : "",
        "email": user.email ?? "",
        "socialId": user.id.toString(),
        "username": user.screenName ?? "",
        "loginType": "twitter",
      };
    } catch (e) {
      rethrow;
    }
  }
}
