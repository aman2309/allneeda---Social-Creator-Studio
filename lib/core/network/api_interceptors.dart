import 'package:dio/dio.dart';
import '../error/exceptions.dart';
import '../error/failures.dart';
import '../error/validation_error.dart';
import '../utils/app_snackbar.dart';

/// API interceptors for error handling
class ApiInterceptors {
  ApiInterceptors._();

  /// Error interceptor for mapping errors to failures and showing snackbars
  static Interceptor errorInterceptor() {
    return InterceptorsWrapper(
      onError: (error, handler) {
        Failure failure;
        String? errorMessage;

        if (error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.sendTimeout ||
            error.type == DioExceptionType.receiveTimeout) {
          errorMessage = 'Connection timeout. Please try again.';
          failure = NetworkFailure(message: errorMessage);
        } else if (error.type == DioExceptionType.connectionError) {
          errorMessage = 'No internet connection. Please check your network.';
          failure = NetworkFailure(message: errorMessage);
        } else if (error.response != null) {
          final statusCode = error.response!.statusCode;
          final responseData = error.response!.data;

          // Extract error message from server response
          // Handle backend response format: { "success": false, "message": "...", "errors": null, "timestamp": "..." }
          // Handle validation errors: { "success": false, "message": "Validation failed", "errors": [{field, message, value}], "timestamp": "..." }
          if (responseData is Map<String, dynamic>) {
            // Check for validation errors (errors array with field/message/value structure)
            final errorsList = responseData['errors'];
            if (errorsList is List && errorsList.isNotEmpty) {
              // Check if it's a validation error format (array of objects with field/message/value)
              final firstError = errorsList.first;
              if (firstError is Map<String, dynamic> &&
                  firstError.containsKey('field') &&
                  firstError.containsKey('message')) {
                // This is a validation error format
                final validationErrors = <ValidationError>[];
                for (final errorItem in errorsList) {
                  if (errorItem is Map<String, dynamic>) {
                    validationErrors.add(
                      ValidationError(
                        field: errorItem['field'] as String? ?? '',
                        message: errorItem['message'] as String? ?? '',
                        value: errorItem['value'],
                      ),
                    );
                  }
                }

                // Use the first validation error message or the main message
                errorMessage =
                    responseData['message'] as String? ??
                    (validationErrors.isNotEmpty
                        ? validationErrors.first.message
                        : 'Validation failed');

                failure = ValidationFailure(
                  message: errorMessage,
                  errors: validationErrors,
                );
              } else {
                // Not validation format, treat as regular error
                errorMessage = responseData['message'] as String?;

                if (errorMessage == null || errorMessage.isEmpty) {
                  errorMessage =
                      responseData['error'] as String? ??
                      responseData['msg'] as String? ??
                      (errorsList is List && errorsList.isNotEmpty
                          ? errorsList.first.toString()
                          : null) ??
                      (responseData['errors'] is Map &&
                              (responseData['errors'] as Map).isNotEmpty
                          ? (responseData['errors'] as Map).values.first
                                .toString()
                          : null);
                }

                errorMessage ??=
                    error.response!.statusMessage ?? 'Server error occurred';

                if (statusCode == 404) {
                  failure = ServerFailure(
                    message: errorMessage,
                    statusCode: statusCode,
                  );
                } else {
                  failure = ServerFailure(
                    message: errorMessage,
                    statusCode: statusCode,
                  );
                }
              }
            } else {
              // No errors array or empty, use regular error handling
              // First, check for 'message' field (handles backend format with success/message/errors/timestamp)
              errorMessage = responseData['message'] as String?;

              // If message is null or empty, try other common formats
              if (errorMessage == null || errorMessage.isEmpty) {
                errorMessage =
                    responseData['error'] as String? ??
                    responseData['msg'] as String? ??
                    (responseData['errors'] is Map &&
                            (responseData['errors'] as Map).isNotEmpty
                        ? (responseData['errors'] as Map).values.first
                              .toString()
                        : null);
              }

              // Final fallback
              errorMessage ??=
                  error.response!.statusMessage ?? 'Server error occurred';

              if (statusCode == 404) {
                failure = ServerFailure(
                  message: errorMessage,
                  statusCode: statusCode,
                );
              } else {
                failure = ServerFailure(
                  message: errorMessage,
                  statusCode: statusCode,
                );
              }
            }
          } else if (responseData is String) {
            errorMessage = responseData;
            failure = ServerFailure(
              message: errorMessage,
              statusCode: statusCode,
            );
          } else {
            errorMessage =
                error.response!.statusMessage ?? 'Server error occurred';
            failure = ServerFailure(
              message: errorMessage,
              statusCode: statusCode,
            );
          }
        } else {
          errorMessage = error.message ?? 'An unknown error occurred';
          failure = UnknownFailure(message: errorMessage);
        }

        // Show snackbar for error message (skip silent background endpoints)
        final requestPath = error.requestOptions.path;
        final isSilentShareTracking = requestPath.contains('Reel_share/create');
        final isRecordingEndpoint = requestPath.contains('recording/start') ||
            requestPath.contains('recording/stop');

        final isUserNotFoundInLive =
            requestPath.contains('SocialMedia_Live/removeUser') &&
            errorMessage?.toLowerCase().contains(
                  "user not found in this live session",
                ) ==
                true;

        if (!isSilentShareTracking &&
            !isRecordingEndpoint &&
            !isUserNotFoundInLive) {
          final statusCode = error.response?.statusCode;
          final isHttpSuccess =
              statusCode != null && statusCode >= 200 && statusCode <= 300;

          if (statusCode != null && !isHttpSuccess) {
            // Any HTTP status outside 200–300 is a server/API error (suppressed when disabled).
            final message = failure is ValidationFailure
                ? failure.getAllMessages()
                : errorMessage;
            AppSnackbar.showServerError(message);
          } else if (failure is ValidationFailure) {
            final validationFailure = failure as ValidationFailure;
            AppSnackbar.showError(validationFailure.getAllMessages());
          } else {
            AppSnackbar.showError(errorMessage);
          }
        }

        return handler.reject(
          DioException(
            requestOptions: error.requestOptions,
            error: failure,
            response: error.response,
            type: error.type,
          ),
        );
      },
    );
  }
}
