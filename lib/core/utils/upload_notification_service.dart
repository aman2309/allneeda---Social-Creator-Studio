// import 'dart:io';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
//
// import 'app_snackbar.dart';
//
// /// Upload notification service using flutter_local_notifications.
// /// Shows system notifications (notification shade) for upload progress with % and cancel.
// class UploadNotificationService {
//   UploadNotificationService._();
//
//   static const int _uploadNotificationId = 9001;
//   static const String _channelId = 'upload_progress';
//   static const String _channelName = 'Upload Progress';
//
//   static FlutterLocalNotificationsPlugin? _plugin;
//   static VoidCallback? _onCancelRequested;
//   static bool _isCancelled = false;
//
//   /// Whether the user has requested cancellation via the notification.
//   static bool get isCancelled => _isCancelled;
//
//   /// Reset the cancelled flag (call before starting a new upload).
//   static void resetCancelled() {
//     _isCancelled = false;
//   }
//
//   /// Initialize the plugin. Call from main() before runApp.
//   static Future<void> initialize() async {
//     if (_plugin != null) return;
//     _plugin = FlutterLocalNotificationsPlugin();
//
//     const android = AndroidInitializationSettings('@mipmap/launcher_icon');
//     const darwin = DarwinInitializationSettings(
//       requestAlertPermission: true,
//       requestBadgePermission: false,
//     );
//     const initSettings = InitializationSettings(
//       android: android,
//       iOS: darwin,
//       macOS: darwin,
//     );
//
//     await _plugin!.initialize(
//       initSettings,
//       onDidReceiveNotificationResponse: _onNotificationResponse,
//     );
//
//     if (Platform.isAndroid) {
//       await _plugin!.resolvePlatformSpecificImplementation<
//           AndroidFlutterLocalNotificationsPlugin>()
//       ?.requestNotificationsPermission();
//     }
//
//     const androidChannel = AndroidNotificationChannel(
//       _channelId,
//       _channelName,
//       description: 'Shows upload progress for posts and stories',
//       importance: Importance.low,
//       playSound: false,
//       enableVibration: false,
//     );
//     await _plugin!.resolvePlatformSpecificImplementation<
//         AndroidFlutterLocalNotificationsPlugin>()
//     ?.createNotificationChannel(androidChannel);
//   }
//
//   static void _onNotificationResponse(NotificationResponse response) {
//     if (response.actionId == 'cancel_upload') {
//       _isCancelled = true;
//       _onCancelRequested?.call();
//       dismiss();
//     }
//   }
//
//   /// Show upload notification (indeterminate or with progress).
//   /// [onCancel] is called when user taps Cancel in the notification.
//   static Future<void> show({
//     String? message,
//     int? progress,
//     VoidCallback? onCancel,
//   }) async {
//     _onCancelRequested = onCancel;
//     _isCancelled = false;
//
//     final plugin = _plugin;
//     if (plugin == null) return;
//
//     final isIndeterminate = progress == null || progress >= 100;
//     final title = message ?? 'Uploading...';
//     final body = !isIndeterminate ? '$progress%' : null;
//
//     final androidDetails = AndroidNotificationDetails(
//       _channelId,
//       _channelName,
//       channelDescription: 'Shows upload progress for posts and stories',
//       importance: Importance.low,
//       priority: Priority.low,
//       showProgress: true,
//       maxProgress: 100,
//       progress: progress?.clamp(0, 100) ?? 0,
//       indeterminate: isIndeterminate,
//       ongoing: true,
//       autoCancel: false,
//       enableVibration: false,
//       playSound: false,
//       onlyAlertOnce: true,
//       actions: <AndroidNotificationAction>[
//         AndroidNotificationAction('cancel_upload', 'Cancel', showsUserInterface: false),
//       ],
//     );
//
//     const darwinDetails = DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: false,
//       presentSound: false,
//     );
//
//     final details = NotificationDetails(
//       android: androidDetails,
//       iOS: darwinDetails,
//       macOS: darwinDetails,
//     );
//
//     await plugin.show(_uploadNotificationId, title, body, details);
//   }
//
//   /// Update upload progress (0-100). Updates the same notification.
//   static Future<void> updateProgress(int? progress) async {
//     if (_isCancelled) return;
//
//     final plugin = _plugin;
//     if (plugin == null) return;
//
//     final isIndeterminate = progress == null || progress >= 100;
//     final body = !isIndeterminate ? '$progress%' : null;
//
//     final androidDetails = AndroidNotificationDetails(
//       _channelId,
//       _channelName,
//       channelDescription: 'Shows upload progress for posts and stories',
//       importance: Importance.low,
//       priority: Priority.low,
//       showProgress: true,
//       maxProgress: 100,
//       progress: progress?.clamp(0, 100) ?? 0,
//       indeterminate: isIndeterminate,
//       ongoing: true,
//       autoCancel: false,
//       enableVibration: false,
//       playSound: false,
//       onlyAlertOnce: true,
//       actions: <AndroidNotificationAction>[
//         AndroidNotificationAction('cancel_upload', 'Cancel', showsUserInterface: false),
//       ],
//     );
//
//     const darwinDetails = DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: false,
//       presentSound: false,
//     );
//
//     final details = NotificationDetails(
//       android: androidDetails,
//       iOS: darwinDetails,
//       macOS: darwinDetails,
//     );
//
//     await plugin.show(_uploadNotificationId, 'Uploading...', body, details);
//   }
//
//   /// Dismiss and show success message.
//   static Future<void> dismissSuccess({String? message}) async {
//     await dismiss();
//     if (message != null && message.isNotEmpty) {
//       final ctx = navigatorKey.currentContext;
//       if (ctx != null) {
//         AppSnackbar.showSuccess(message, context: ctx);
//       }
//     }
//   }
//
//   /// Dismiss upload notification.
//   static Future<void> dismiss() async {
//     await _plugin?.cancel(_uploadNotificationId);
//     _onCancelRequested = null;
//   }
// }

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'app_snackbar.dart';

// class UploadNotificationService {
//   UploadNotificationService._();
//
//   static const int _uploadNotificationId = 9001;
//   static const String _channelId = 'upload_progress';
//   static const String _channelName = 'Upload Progress';
//
//   static FlutterLocalNotificationsPlugin? _plugin;
//   static VoidCallback? _onCancelRequested;
//
//   /// STATES
//   static bool isUploading = false;
//   static bool isPaused = false;
//   static bool _isCancelled = false;
//
//   static bool get isCancelled => _isCancelled;
//
//   /// CONTROL METHODS
//   static void pause() => isPaused = true;
//   static void resume() => isPaused = false;
//   // static void cancel() {
//   //   _isCancelled = true;
//   //   isUploading = false;
//   // }
//
//   static void cancel() {
//     _isCancelled = true;
//     isUploading = false;
//
//     // 🔥 instant remove notification
//     dismiss();
//   }
//
//   static void resetCancelled() => _isCancelled = false;
//
//   /// INIT
//   static Future<void> initialize() async {
//     if (_plugin != null) return;
//     _plugin = FlutterLocalNotificationsPlugin();
//
//     const android = AndroidInitializationSettings('@mipmap/launcher_icon');
//     const darwin = DarwinInitializationSettings(
//       requestAlertPermission: true,
//       requestBadgePermission: false,
//     );
//
//     const initSettings = InitializationSettings(
//       android: android,
//       iOS: darwin,
//       macOS: darwin,
//     );
//
//     await _plugin!.initialize(
//       initSettings,
//       onDidReceiveNotificationResponse: _onNotificationResponse,
//     );
//
//     if (Platform.isAndroid) {
//       await _plugin!
//           .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
//           ?.requestNotificationsPermission();
//     }
//
//     const androidChannel = AndroidNotificationChannel(
//       _channelId,
//       _channelName,
//       description: 'Shows upload progress for posts and stories',
//       importance: Importance.low,
//       playSound: false,
//       enableVibration: false,
//     );
//
//     await _plugin!
//         .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
//         ?.createNotificationChannel(androidChannel);
//   }
//
//   /// HANDLE BUTTON ACTIONS
//   static void _onNotificationResponse(NotificationResponse response) {
//     if (response.actionId == 'cancel_upload') {
//       _isCancelled = true;
//       _onCancelRequested?.call();
//       dismiss();
//     }
//     if (response.actionId == 'pause_upload') {
//       if (isPaused) {
//         resume();
//       } else {
//         pause();
//       }
//       // Refresh notification UI
//       updateProgress(null);
//     }
//   }
//
//   /// SHOW NOTIFICATION
//   static Future<void> show({String? message, int? progress, VoidCallback? onCancel}) async {
//     _onCancelRequested = onCancel;
//     _isCancelled = false;
//     isUploading = true;
//
//     final plugin = _plugin;
//     if (plugin == null) return;
//
//     final isIndeterminate = progress == null || progress >= 100;
//     final title = isPaused ? 'Upload Paused' : (message ?? 'Uploading...');
//     final body = !isIndeterminate ? '$progress%' : null;
//
//     final androidDetails = AndroidNotificationDetails(
//       _channelId,
//       _channelName,
//       channelDescription: 'Shows upload progress',
//       importance: Importance.low,
//       priority: Priority.low,
//       showProgress: true,
//       maxProgress: 100,
//       progress: progress?.clamp(0, 100) ?? 0,
//       indeterminate: isIndeterminate,
//       ongoing: true,
//       autoCancel: false,
//       enableVibration: false,
//       playSound: false,
//       onlyAlertOnce: true,
//       actions: <AndroidNotificationAction>[
//         AndroidNotificationAction(
//           'pause_upload',
//           isPaused ? 'Resume' : 'Pause',
//           showsUserInterface: false,
//         ),
//         AndroidNotificationAction(
//           'cancel_upload',
//           'Cancel',
//           showsUserInterface: false,
//         ),
//       ],
//     );
//
//     const darwinDetails = DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: false,
//       presentSound: false,
//     );
//
//     final details = NotificationDetails(android: androidDetails, iOS: darwinDetails, macOS: darwinDetails);
//     await plugin.show(_uploadNotificationId, title, body, details);
//   }
//
//   /// UPDATE PROGRESS
//   static Future<void> updateProgress(int? progress) async {
//     if (_isCancelled) return;
//
//     final plugin = _plugin;
//     if (plugin == null) return;
//
//     final isIndeterminate = progress == null || progress >= 100;
//     final title = isPaused ? 'Upload Paused' : 'Uploading...';
//     final body = !isIndeterminate ? '$progress%' : null;
//
//     final androidDetails = AndroidNotificationDetails(
//       _channelId,
//       _channelName,
//       channelDescription: 'Shows upload progress',
//       importance: Importance.low,
//       priority: Priority.low,
//       showProgress: true,
//       maxProgress: 100,
//       progress: progress?.clamp(0, 100) ?? 0,
//       indeterminate: isIndeterminate,
//       ongoing: true,
//       autoCancel: false,
//       enableVibration: false,
//       playSound: false,
//       onlyAlertOnce: true,
//       actions: <AndroidNotificationAction>[
//         AndroidNotificationAction('pause_upload', isPaused ? 'Resume' : 'Pause', showsUserInterface: false),
//         AndroidNotificationAction('cancel_upload', 'Cancel', showsUserInterface: false),
//       ],
//     );
//
//     const darwinDetails = DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: false,
//       presentSound: false,
//     );
//
//     final details = NotificationDetails(android: androidDetails, iOS: darwinDetails, macOS: darwinDetails);
//     await plugin.show(_uploadNotificationId, title, body, details);
//   }
//
//   /// DISMISS
//   static Future<void> dismiss() async {
//     await _plugin?.cancel(_uploadNotificationId);
//     _onCancelRequested = null;
//     isPaused = false;
//     _isCancelled = false;
//     isUploading = false;
//   }
//
//   /// SUCCESS
//   static Future<void> dismissSuccess({String? message}) async {
//     await dismiss();
//     if (message != null && message.isNotEmpty) {
//       final ctx = navigatorKey.currentContext;
//       if (ctx != null) AppSnackbar.showSuccess(message, context: ctx);
//     }
//   }
// }

///15 April
// class UploadNotificationService {
//   UploadNotificationService._();
//
//   static const int _uploadNotificationId = 9001;
//   static const String _channelId = 'upload_progress';
//   static const String _channelName = 'Upload Progress';
//
//   static FlutterLocalNotificationsPlugin? _plugin;
//   static VoidCallback? _onCancelRequested;
//
//   /// STATES
//   static bool isUploading = false;
//   static bool isPaused = false;
//   static bool _isCancelled = false;
//
//   static bool get isCancelled => _isCancelled;
//
//   /// CONTROL METHODS
//   static void pause() {
//     isPaused = true;
//     updateProgress(null); // 🔥 refresh UI instantly
//   }
//
//   static void resume() {
//     isPaused = false;
//     updateProgress(null); // 🔥 refresh UI instantly
//   }
//
//   static void cancel() {
//     _isCancelled = true;
//     isUploading = false;
//
//     _onCancelRequested?.call(); // 🔥 notify listener
//
//     dismiss(); // 🔥 remove notification instantly
//   }
//
//   static void resetCancelled() => _isCancelled = false;
//
//   /// INIT
//   static Future<void> initialize() async {
//     if (_plugin != null) return;
//     _plugin = FlutterLocalNotificationsPlugin();
//
//     const android = AndroidInitializationSettings('@mipmap/launcher_icon');
//     const darwin = DarwinInitializationSettings(
//       requestAlertPermission: true,
//       requestBadgePermission: false,
//     );
//
//     const initSettings = InitializationSettings(
//       android: android,
//       iOS: darwin,
//       macOS: darwin,
//     );
//
//     await _plugin!.initialize(
//       initSettings,
//       onDidReceiveNotificationResponse: _onNotificationResponse,
//     );
//
//     if (Platform.isAndroid) {
//       await _plugin!
//           .resolvePlatformSpecificImplementation<
//           AndroidFlutterLocalNotificationsPlugin>()
//           ?.requestNotificationsPermission();
//     }
//
//     const androidChannel = AndroidNotificationChannel(
//       _channelId,
//       _channelName,
//       description: 'Shows upload progress for posts and stories',
//       importance: Importance.low,
//       playSound: false,
//       enableVibration: false,
//     );
//
//     await _plugin!
//         .resolvePlatformSpecificImplementation<
//         AndroidFlutterLocalNotificationsPlugin>()
//         ?.createNotificationChannel(androidChannel);
//   }
//
//   /// HANDLE BUTTON ACTIONS
//   static void _onNotificationResponse(NotificationResponse response) {
//     if (response.actionId == 'cancel_upload') {
//       cancel();
//     }
//
//     if (response.actionId == 'pause_upload') {
//       if (isPaused) {
//         resume();
//       } else {
//         pause();
//       }
//     }
//   }
//
//   /// SHOW NOTIFICATION
//   static Future<void> show({
//     String? message,
//     int? progress,
//     VoidCallback? onCancel,
//   }) async {
//     _onCancelRequested = onCancel;
//     _isCancelled = false;
//     isUploading = true;
//     isPaused = false; // 🔥 reset pause
//
//     final plugin = _plugin;
//     if (plugin == null) return;
//
//     final isIndeterminate = progress == null || progress >= 100;
//     final title = isPaused
//         ? 'Upload Paused'
//         : (message ?? 'Uploading...');
//     final body = !isIndeterminate ? '$progress%' : null;
//
//     final androidDetails = AndroidNotificationDetails(
//       _channelId,
//       _channelName,
//       channelDescription: 'Shows upload progress',
//       importance: Importance.low,
//       priority: Priority.low,
//       showProgress: true,
//       maxProgress: 100,
//       progress: progress?.clamp(0, 100) ?? 0,
//       indeterminate: isIndeterminate,
//       ongoing: true,
//       autoCancel: false,
//       enableVibration: false,
//       playSound: false,
//       onlyAlertOnce: true,
//       actions: <AndroidNotificationAction>[
//         AndroidNotificationAction(
//           'pause_upload',
//           isPaused ? 'Resume' : 'Pause',
//           showsUserInterface: false,
//         ),
//         AndroidNotificationAction(
//           'cancel_upload',
//           'Cancel',
//           showsUserInterface: false,
//         ),
//       ],
//     );
//
//     const darwinDetails = DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: false,
//       presentSound: false,
//     );
//
//     final details = NotificationDetails(
//       android: androidDetails,
//       iOS: darwinDetails,
//       macOS: darwinDetails,
//     );
//
//     await plugin.show(_uploadNotificationId, title, body, details);
//   }
//
//   /// UPDATE PROGRESS
//   static Future<void> updateProgress(int? progress) async {
//     if (_isCancelled) return;
//
//     final plugin = _plugin;
//     if (plugin == null) return;
//
//     final isIndeterminate = progress == null || progress >= 100;
//
//     final title = isPaused ? 'Upload Paused' : 'Uploading...';
//     final body = !isIndeterminate ? '$progress%' : null;
//
//     final androidDetails = AndroidNotificationDetails(
//       _channelId,
//       _channelName,
//       channelDescription: 'Shows upload progress',
//       importance: Importance.low,
//       priority: Priority.low,
//       showProgress: true,
//       maxProgress: 100,
//       progress: progress?.clamp(0, 100) ?? 0,
//       indeterminate: isIndeterminate,
//       ongoing: true,
//       autoCancel: false,
//       enableVibration: false,
//       playSound: false,
//       onlyAlertOnce: true,
//       actions: <AndroidNotificationAction>[
//         AndroidNotificationAction(
//           'pause_upload',
//           isPaused ? 'Resume' : 'Pause',
//           showsUserInterface: false,
//         ),
//         AndroidNotificationAction(
//           'cancel_upload',
//           'Cancel',
//           showsUserInterface: false,
//         ),
//       ],
//     );
//
//     const darwinDetails = DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: false,
//       presentSound: false,
//     );
//
//     final details = NotificationDetails(
//       android: androidDetails,
//       iOS: darwinDetails,
//       macOS: darwinDetails,
//     );
//
//     await plugin.show(_uploadNotificationId, title, body, details);
//   }
//
//   /// DISMISS
//   static Future<void> dismiss() async {
//     await _plugin?.cancel(_uploadNotificationId);
//
//     _onCancelRequested = null;
//     isPaused = false;
//     isUploading = false;
//
//     // ❗ DO NOT reset _isCancelled here (important)
//   }
//
//   /// SUCCESS
//   static Future<void> dismissSuccess({String? message}) async {
//     await dismiss();
//
//     if (message != null && message.isNotEmpty) {
//       final ctx = navigatorKey.currentContext;
//       if (ctx != null) {
//         AppSnackbar.showSuccess(message, context: ctx);
//       }
//     }
//   }
// }

// import 'dart:io';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
//
// import 'app_snackbar.dart';
//
// /// Upload notification service using flutter_local_notifications.
// /// Shows system notifications (notification shade) for upload progress with % and cancel.
// class UploadNotificationService {
//   UploadNotificationService._();
//
//   static const int _uploadNotificationId = 9001;
//   static const String _channelId = 'upload_progress';
//   static const String _channelName = 'Upload Progress';
//
//   static FlutterLocalNotificationsPlugin? _plugin;
//   static VoidCallback? _onCancelRequested;
//   static bool _isCancelled = false;
//
//   /// Whether the user has requested cancellation via the notification.
//   static bool get isCancelled => _isCancelled;
//
//   /// Reset the cancelled flag (call before starting a new upload).
//   static void resetCancelled() {
//     _isCancelled = false;
//   }
//
//   /// Initialize the plugin. Call from main() before runApp.
//   static Future<void> initialize() async {
//     if (_plugin != null) return;
//     _plugin = FlutterLocalNotificationsPlugin();
//
//     const android = AndroidInitializationSettings('@mipmap/launcher_icon');
//     const darwin = DarwinInitializationSettings(
//       requestAlertPermission: true,
//       requestBadgePermission: false,
//     );
//     const initSettings = InitializationSettings(
//       android: android,
//       iOS: darwin,
//       macOS: darwin,
//     );
//
//     await _plugin!.initialize(
//       initSettings,
//       onDidReceiveNotificationResponse: _onNotificationResponse,
//     );
//
//     if (Platform.isAndroid) {
//       await _plugin!.resolvePlatformSpecificImplementation<
//           AndroidFlutterLocalNotificationsPlugin>()
//       ?.requestNotificationsPermission();
//     }
//
//     const androidChannel = AndroidNotificationChannel(
//       _channelId,
//       _channelName,
//       description: 'Shows upload progress for posts and stories',
//       importance: Importance.low,
//       playSound: false,
//       enableVibration: false,
//     );
//     await _plugin!.resolvePlatformSpecificImplementation<
//         AndroidFlutterLocalNotificationsPlugin>()
//     ?.createNotificationChannel(androidChannel);
//   }
//
//   static void _onNotificationResponse(NotificationResponse response) {
//     if (response.actionId == 'cancel_upload') {
//       _isCancelled = true;
//       _onCancelRequested?.call();
//       dismiss();
//     }
//   }
//
//   /// Show upload notification (indeterminate or with progress).
//   /// [onCancel] is called when user taps Cancel in the notification.
//   static Future<void> show({
//     String? message,
//     int? progress,
//     VoidCallback? onCancel,
//   }) async {
//     _onCancelRequested = onCancel;
//     _isCancelled = false;
//
//     final plugin = _plugin;
//     if (plugin == null) return;
//
//     final isIndeterminate = progress == null || progress >= 100;
//     final title = message ?? 'Uploading...';
//     final body = !isIndeterminate ? '$progress%' : null;
//
//     final androidDetails = AndroidNotificationDetails(
//       _channelId,
//       _channelName,
//       channelDescription: 'Shows upload progress for posts and stories',
//       importance: Importance.low,
//       priority: Priority.low,
//       showProgress: true,
//       maxProgress: 100,
//       progress: progress?.clamp(0, 100) ?? 0,
//       indeterminate: isIndeterminate,
//       ongoing: true,
//       autoCancel: false,
//       enableVibration: false,
//       playSound: false,
//       onlyAlertOnce: true,
//       actions: <AndroidNotificationAction>[
//         AndroidNotificationAction('cancel_upload', 'Cancel', showsUserInterface: false),
//       ],
//     );
//
//     const darwinDetails = DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: false,
//       presentSound: false,
//     );
//
//     final details = NotificationDetails(
//       android: androidDetails,
//       iOS: darwinDetails,
//       macOS: darwinDetails,
//     );
//
//     await plugin.show(_uploadNotificationId, title, body, details);
//   }
//
//   /// Update upload progress (0-100). Updates the same notification.
//   static Future<void> updateProgress(int? progress) async {
//     if (_isCancelled) return;
//
//     final plugin = _plugin;
//     if (plugin == null) return;
//
//     final isIndeterminate = progress == null || progress >= 100;
//     final body = !isIndeterminate ? '$progress%' : null;
//
//     final androidDetails = AndroidNotificationDetails(
//       _channelId,
//       _channelName,
//       channelDescription: 'Shows upload progress for posts and stories',
//       importance: Importance.low,
//       priority: Priority.low,
//       showProgress: true,
//       maxProgress: 100,
//       progress: progress?.clamp(0, 100) ?? 0,
//       indeterminate: isIndeterminate,
//       ongoing: true,
//       autoCancel: false,
//       enableVibration: false,
//       playSound: false,
//       onlyAlertOnce: true,
//       actions: <AndroidNotificationAction>[
//         AndroidNotificationAction('cancel_upload', 'Cancel', showsUserInterface: false),
//       ],
//     );
//
//     const darwinDetails = DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: false,
//       presentSound: false,
//     );
//
//     final details = NotificationDetails(
//       android: androidDetails,
//       iOS: darwinDetails,
//       macOS: darwinDetails,
//     );
//
//     await plugin.show(_uploadNotificationId, 'Uploading...', body, details);
//   }
//
//   /// Dismiss and show success message.
//   static Future<void> dismissSuccess({String? message}) async {
//     await dismiss();
//     if (message != null && message.isNotEmpty) {
//       final ctx = navigatorKey.currentContext;
//       if (ctx != null) {
//         AppSnackbar.showSuccess(message, context: ctx);
//       }
//     }
//   }
//
//   /// Dismiss upload notification.
//   static Future<void> dismiss() async {
//     await _plugin?.cancel(_uploadNotificationId);
//     _onCancelRequested = null;
//   }
// }

// class UploadNotificationService {
//   UploadNotificationService._();
//
//   static const int _uploadNotificationId = 9001;
//   static const String _channelId = 'upload_progress';
//   static const String _channelName = 'Upload Progress';
//
//   static FlutterLocalNotificationsPlugin? _plugin;
//   static VoidCallback? _onCancelRequested;
//
//   /// STATES
//   static bool isUploading = false;
//   static bool isPaused = false;
//   static bool _isCancelled = false;
//
//   static bool get isCancelled => _isCancelled;
//
//   /// CONTROL METHODS
//   static void pause() => isPaused = true;
//   static void resume() => isPaused = false;
//   // static void cancel() {
//   //   _isCancelled = true;
//   //   isUploading = false;
//   // }
//
//   static void cancel() {
//     _isCancelled = true;
//     isUploading = false;
//
//     // 🔥 instant remove notification
//     dismiss();
//   }
//
//   static void resetCancelled() => _isCancelled = false;
//
//   /// INIT
//   static Future<void> initialize() async {
//     if (_plugin != null) return;
//     _plugin = FlutterLocalNotificationsPlugin();
//
//     const android = AndroidInitializationSettings('@mipmap/launcher_icon');
//     const darwin = DarwinInitializationSettings(
//       requestAlertPermission: true,
//       requestBadgePermission: false,
//     );
//
//     const initSettings = InitializationSettings(
//       android: android,
//       iOS: darwin,
//       macOS: darwin,
//     );
//
//     await _plugin!.initialize(
//       initSettings,
//       onDidReceiveNotificationResponse: _onNotificationResponse,
//     );
//
//     if (Platform.isAndroid) {
//       await _plugin!
//           .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
//           ?.requestNotificationsPermission();
//     }
//
//     const androidChannel = AndroidNotificationChannel(
//       _channelId,
//       _channelName,
//       description: 'Shows upload progress for posts and stories',
//       importance: Importance.low,
//       playSound: false,
//       enableVibration: false,
//     );
//
//     await _plugin!
//         .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
//         ?.createNotificationChannel(androidChannel);
//   }
//
//   /// HANDLE BUTTON ACTIONS
//   static void _onNotificationResponse(NotificationResponse response) {
//     if (response.actionId == 'cancel_upload') {
//       _isCancelled = true;
//       _onCancelRequested?.call();
//       dismiss();
//     }
//     if (response.actionId == 'pause_upload') {
//       if (isPaused) {
//         resume();
//       } else {
//         pause();
//       }
//       // Refresh notification UI
//       updateProgress(null);
//     }
//   }
//
//   /// SHOW NOTIFICATION
//   static Future<void> show({String? message, int? progress, VoidCallback? onCancel}) async {
//     _onCancelRequested = onCancel;
//     _isCancelled = false;
//     isUploading = true;
//
//     final plugin = _plugin;
//     if (plugin == null) return;
//
//     final isIndeterminate = progress == null || progress >= 100;
//     final title = isPaused ? 'Upload Paused' : (message ?? 'Uploading...');
//     final body = !isIndeterminate ? '$progress%' : null;
//
//     final androidDetails = AndroidNotificationDetails(
//       _channelId,
//       _channelName,
//       channelDescription: 'Shows upload progress',
//       importance: Importance.low,
//       priority: Priority.low,
//       showProgress: true,
//       maxProgress: 100,
//       progress: progress?.clamp(0, 100) ?? 0,
//       indeterminate: isIndeterminate,
//       ongoing: true,
//       autoCancel: false,
//       enableVibration: false,
//       playSound: false,
//       onlyAlertOnce: true,
//       actions: <AndroidNotificationAction>[
//         AndroidNotificationAction(
//           'pause_upload',
//           isPaused ? 'Resume' : 'Pause',
//           showsUserInterface: false,
//         ),
//         AndroidNotificationAction(
//           'cancel_upload',
//           'Cancel',
//           showsUserInterface: false,
//         ),
//       ],
//     );
//
//     const darwinDetails = DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: false,
//       presentSound: false,
//     );
//
//     final details = NotificationDetails(android: androidDetails, iOS: darwinDetails, macOS: darwinDetails);
//     await plugin.show(_uploadNotificationId, title, body, details);
//   }
//
//   /// UPDATE PROGRESS
//   static Future<void> updateProgress(int? progress) async {
//     if (_isCancelled) return;
//
//     final plugin = _plugin;
//     if (plugin == null) return;
//
//     final isIndeterminate = progress == null || progress >= 100;
//     final title = isPaused ? 'Upload Paused' : 'Uploading...';
//     final body = !isIndeterminate ? '$progress%' : null;
//
//     final androidDetails = AndroidNotificationDetails(
//       _channelId,
//       _channelName,
//       channelDescription: 'Shows upload progress',
//       importance: Importance.low,
//       priority: Priority.low,
//       showProgress: true,
//       maxProgress: 100,
//       progress: progress?.clamp(0, 100) ?? 0,
//       indeterminate: isIndeterminate,
//       ongoing: true,
//       autoCancel: false,
//       enableVibration: false,
//       playSound: false,
//       onlyAlertOnce: true,
//       actions: <AndroidNotificationAction>[
//         AndroidNotificationAction('pause_upload', isPaused ? 'Resume' : 'Pause', showsUserInterface: false),
//         AndroidNotificationAction('cancel_upload', 'Cancel', showsUserInterface: false),
//       ],
//     );
//
//     const darwinDetails = DarwinNotificationDetails(
//       presentAlert: true,
//       presentBadge: false,
//       presentSound: false,
//     );
//
//     final details = NotificationDetails(android: androidDetails, iOS: darwinDetails, macOS: darwinDetails);
//     await plugin.show(_uploadNotificationId, title, body, details);
//   }
//
//   /// DISMISS
//   static Future<void> dismiss() async {
//     await _plugin?.cancel(_uploadNotificationId);
//     _onCancelRequested = null;
//     isPaused = false;
//     _isCancelled = false;
//     isUploading = false;
//   }
//
//   /// SUCCESS
//   static Future<void> dismissSuccess({String? message}) async {
//     await dismiss();
//     if (message != null && message.isNotEmpty) {
//       final ctx = navigatorKey.currentContext;
//       if (ctx != null) AppSnackbar.showSuccess(message, context: ctx);
//     }
//   }
// }

class UploadController {
  static bool isPaused = false;
  static bool isCancelled = false;

  static void pause() {
    isPaused = true;
  }

  static void resume() {
    isPaused = false;
  }

  static void cancel() {
    isCancelled = true;
  }

  static void reset() {
    isPaused = false;
    isCancelled = false;
  }
}
// @pragma('vm:entry-point')
// void notificationTapBackground(NotificationResponse response) {
//   print("🔥 BACKGROUND CLICK: ${response.actionId}");
//
//   if (response.actionId == 'cancel_upload') {
//     UploadNotificationService.cancel();
//   }
//
//   if (response.actionId == 'pause_upload') {
//     if (UploadNotificationService.isPaused) {
//       UploadNotificationService.resume();
//     } else {
//       UploadNotificationService.pause();
//     }
//   }
// }

// @pragma('vm:entry-point')
// void notificationTapBackground(NotificationResponse response) {
//   WidgetsFlutterBinding.ensureInitialized(); // 🔥 MUST
//
//   print("🔥 BACKGROUND CLICK: ${response.actionId}");
//
//   switch (response.actionId) {
//     case 'pause_upload':
//       if (UploadController.isPaused) {
//         print("▶️ RESUME CLICKED");
//         UploadNotificationService.resume();
//       } else {
//         print("⏸️ PAUSE CLICKED");
//         UploadNotificationService.pause();
//       }
//       break;
//
//     case 'cancel_upload':
//       print("❌ CANCEL CLICKED");
//       UploadNotificationService.cancel();
//       break;
//
//     default:
//       print("⚠️ UNKNOWN ACTION");
//   }
// }
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  WidgetsFlutterBinding.ensureInitialized(); // ✅ MUST

  print("🔥 BACKGROUND CLICK: ${response.actionId}");

  if (response.actionId == 'pause_upload') {
    if (UploadController.isPaused) {
      print("▶️ RESUME CLICKED");
      UploadNotificationService.resume();
    } else {
      print("⏸️ PAUSE CLICKED");
      UploadNotificationService.pause();
    }
  }

  if (response.actionId == 'cancel_upload') {
    print("❌ CANCEL CLICKED");
    UploadNotificationService.cancel();
  }
}

class UploadNotificationService {
  UploadNotificationService._();

  static const int _uploadNotificationId = 9001;
  static const String _channelId = 'upload_progress';
  static const String _channelName = 'Upload Progress';

  static FlutterLocalNotificationsPlugin? _plugin;
  static VoidCallback? _onCancelRequested;

  /// STATES
  static bool isUploading = false;
  static bool isPaused = false;
  static bool _isCancelled = false;

  static bool get isCancelled => _isCancelled;

  /// CONTROL METHODS
  // static void pause() {
  //   isPaused = true;
  //   updateProgress(null); // 🔥 refresh UI instantly
  // }
  //
  // static void resume() {
  //   isPaused = false;
  //   updateProgress(null); // 🔥 refresh UI instantly
  // }

  static void pause() {
    print("⏸️ PAUSED");
    isPaused = true;
    UploadController.pause();
  }

  static void resume() {
    print("▶️ RESUMED");
    isPaused = false;
    UploadController.resume();
  }
  // static void cancel() {
  //   _isCancelled = true;
  //   isUploading = false;
  //
  //   _onCancelRequested?.call(); // 🔥 notify listener
  //
  //   dismiss(); // 🔥 remove notification instantly
  // }

  // static void cancel() {
  //   _isCancelled = true;
  //   isUploading = false;
  //
  //   UploadController.cancel(); // 🔥 ADD THIS
  //
  //   _onCancelRequested?.call();
  //
  //   dismiss();
  // }
  static void cancel() {
    print("❌ CANCELLED");

    _isCancelled = true;
    isUploading = false;

    UploadController.cancel();

    _onCancelRequested?.call();

    dismiss();
  }

  static Future<void> checkPauseCancel() async {
    while (UploadController.isPaused) {
      await Future.delayed(const Duration(milliseconds: 300));
    }

    if (UploadController.isCancelled) {
      throw Exception("Upload Cancelled");
    }
  }

  static void resetCancelled() => _isCancelled = false;

  /// INIT
  static Future<void> initialize() async {
    if (_plugin != null) return;
    _plugin = FlutterLocalNotificationsPlugin();

    const android = AndroidInitializationSettings('@mipmap/launcher_icon');
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: false,
    );

    const initSettings = InitializationSettings(
      android: android,
      iOS: darwin,
      macOS: darwin,
    );

    // await _plugin!.initialize(
    //   initSettings,
    //   onDidReceiveNotificationResponse: _onNotificationResponse,
    // );
    await _plugin!.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
      // onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    if (Platform.isAndroid) {
      await _plugin!
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    }

    const androidChannel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: 'Shows upload progress for posts and stories',
      importance: Importance.low,
      playSound: false,
      enableVibration: false,
    );

    await _plugin!
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(androidChannel);
  }

  /// HANDLE BUTTON ACTIONS
  // static void _onNotificationResponse(NotificationResponse response) {
  //   if (response.actionId == 'cancel_upload') {
  //     cancel();
  //   }
  //
  //   if (response.actionId == 'pause_upload') {
  //     if (isPaused) {
  //       resume();
  //     } else {
  //       pause();
  //     }
  //   }
  // }

  // static void _onNotificationResponse(NotificationResponse response) {
  //   print("🔘 Notification Click: ${response.actionId}");
  //
  //   if (response.actionId == 'cancel_upload') {
  //     print("❌ CANCEL CLICKED");
  //
  //     cancel(); // already handles everything
  //   }
  //
  //   if (response.actionId == 'pause_upload') {
  //     if (isPaused) {
  //       print("▶️ RESUME CLICKED");
  //       resume();
  //     } else {
  //       print("⏸️ PAUSE CLICKED");
  //       pause();
  //     }
  //   }
  // }

  static void _onNotificationResponse(NotificationResponse response) {
    print("🔥 FOREGROUND CLICK: ${response.actionId}");

    if (response.actionId == 'pause_upload') {
      if (isPaused) {
        print("▶️ RESUME CLICKED");
        resume();
      } else {
        print("⏸️ PAUSE CLICKED");
        pause();
      }
    }

    if (response.actionId == 'cancel_upload') {
      print("❌ CANCEL CLICKED");
      cancel();
    }
  }

  /// SHOW NOTIFICATION
  static Future<void> show({
    String? message,
    int? progress,
    VoidCallback? onCancel,
  }) async {
    UploadController.reset();

    _onCancelRequested = onCancel;
    _isCancelled = false;
    isUploading = true;
    isPaused = false; // 🔥 reset pause

    final plugin = _plugin;
    if (plugin == null) return;
    final safeProgress = (progress ?? 0).clamp(0, 100);

    /// 🔥 DEBUG
    print("📢 SHOW NOTIFICATION");
    print("Progress: $safeProgress");
    print("Paused: $isPaused");

    final isIndeterminate = progress == null || progress >= 100;

    // final title = isPaused
    //     ? 'Upload Paused'
    //     : (message ?? 'Uploading...');
    // final body = !isIndeterminate ? '$progress%' : null;

    final title = isPaused ? 'Upload Paused' : (message ?? 'Uploading...');
    final body = '$safeProgress%';

    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Shows upload progress',
      importance: Importance.low,
      priority: Priority.low,
      showProgress: true,
      maxProgress: 100,
      progress: safeProgress,
      // indeterminate: isIndeterminate,
      // indeterminate: false, // 🔥 IMPORTANT FIX
      indeterminate: false, // 🔥 IMPORTANT FIX

      ongoing: true,
      autoCancel: false,
      enableVibration: false,
      playSound: false,
      onlyAlertOnce: true,
      // actions: <AndroidNotificationAction>[
      //   AndroidNotificationAction(
      //     'pause_upload',
      //     isPaused ? 'Resume' : 'Pause',
      //     showsUserInterface: true,
      //     // showsUserInterface: true, // 🔥 CHANGE THIS
      //
      //   ),
      //   AndroidNotificationAction(
      //     'cancel_upload',
      //     'Cancel',
      //     showsUserInterface: true,
      //     // showsUserInterface: true, // 🔥 CHANGE THIS
      //
      //   ),
      // ],
    );

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: false,
      presentSound: false,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );

    await plugin.show(_uploadNotificationId, title, body, details);
  }

  /// UPDATE PROGRESS
  // static Future<void> updateProgress(int? progress) async {
  //   if (_isCancelled) return;
  //
  //   final plugin = _plugin;
  //   if (plugin == null) return;
  //
  //   final isIndeterminate = progress == null || progress >= 100;
  //
  //   final title = isPaused ? 'Upload Paused' : 'Uploading...';
  //   final body = !isIndeterminate ? '$progress%' : null;
  //
  //   final androidDetails = AndroidNotificationDetails(
  //     _channelId,
  //     _channelName,
  //     channelDescription: 'Shows upload progress',
  //     importance: Importance.low,
  //     priority: Priority.low,
  //     showProgress: true,
  //     maxProgress: 100,
  //     progress: progress?.clamp(0, 100) ?? 0,
  //     indeterminate: isIndeterminate,
  //     ongoing: true,
  //     autoCancel: false,
  //     enableVibration: false,
  //     playSound: false,
  //     onlyAlertOnce: true,
  //     actions: <AndroidNotificationAction>[
  //       AndroidNotificationAction(
  //         'pause_upload',
  //         isPaused ? 'Resume' : 'Pause',
  //         showsUserInterface: false,
  //       ),
  //       AndroidNotificationAction(
  //         'cancel_upload',
  //         'Cancel',
  //         showsUserInterface: false,
  //       ),
  //     ],
  //   );
  //
  //   const darwinDetails = DarwinNotificationDetails(
  //     presentAlert: true,
  //     presentBadge: false,
  //     presentSound: false,
  //   );
  //
  //   final details = NotificationDetails(
  //     android: androidDetails,
  //     iOS: darwinDetails,
  //     macOS: darwinDetails,
  //   );
  //
  //   await plugin.show(_uploadNotificationId, title, body, details);
  // }

  static Future<void> updateProgress(int? progress) async {
    if (_isCancelled) return;

    if (isPaused) return;

    final plugin = _plugin;
    if (plugin == null) return;

    final safeProgress = (progress ?? 0).clamp(0, 100);

    /// 🔥 DEBUG LOGS
    print("📊 UPDATE PROGRESS");
    print("Progress: $safeProgress%");
    print("Paused: $isPaused");
    print("Cancelled: $_isCancelled");
    // if (safeProgress >= 100) {
    //   print("✅ UPLOAD COMPLETE → DISMISS");
    //
    //   await Future.delayed(const Duration(milliseconds: 500));
    //
    //   await dismiss(); // 🔥 REMOVE NOTIFICATION
    //
    //   return;
    // }
    if (safeProgress >= 100 && !isPaused) {
      print("✅ COMPLETE → DISMISS");

      await Future.delayed(const Duration(milliseconds: 500));
      await dismiss();
      return;
    }
    final title = isPaused ? 'Upload Paused' : 'Uploading...';
    final body = '$safeProgress%';

    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Shows upload progress',
      importance: Importance.low,
      priority: Priority.low,
      showProgress: true,
      maxProgress: 100,
      progress: safeProgress,
      indeterminate: false, // 🔥 IMPORTANT FIX
      ongoing: true,
      autoCancel: false,
      enableVibration: false,
      playSound: false,
      onlyAlertOnce: true,
      // actions: <AndroidNotificationAction>[
      //   AndroidNotificationAction(
      //     'pause_upload',
      //     isPaused ? 'Resume' : 'Pause',
      //     showsUserInterface: false,
      //     // showsUserInterface: true, // ✅ FIX
      //
      //   ),
      //   AndroidNotificationAction(
      //     'cancel_upload',
      //     'Cancel',
      //     showsUserInterface: false,
      //     // showsUserInterface: true, // ✅ FIX
      //
      //   ),
      // ],
    );

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: false,
      presentSound: false,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );

    await plugin.show(_uploadNotificationId, title, body, details);
  }

  /// DISMISS
  // static Future<void> dismiss() async {
  //   await _plugin?.cancel(_uploadNotificationId);
  //
  //   _onCancelRequested = null;
  //
  //   isPaused = false;
  //   isUploading = false;
  //
  //   // ❗ DO NOT reset _isCancelled here (important)
  // }

  static Future<void> dismiss() async {
    await _plugin?.cancel(_uploadNotificationId);

    _onCancelRequested = null;

    /// 🔥 FULL RESET
    isPaused = false;
    isUploading = false;
    _isCancelled = false;
    UploadController.reset();
  }

  /// SUCCESS
  static Future<void> dismissSuccess({String? message}) async {
    await dismiss();

    if (message != null && message.isNotEmpty) {
      final ctx = navigatorKey.currentContext;
      if (ctx != null) {
        AppSnackbar.showSuccess(message, context: ctx);
      }
    }
  }
}
