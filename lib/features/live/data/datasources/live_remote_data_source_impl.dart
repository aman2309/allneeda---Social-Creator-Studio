import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/live_recording_model.dart';
import '../../domain/entities/live_recording.dart';
import '../../domain/entities/guest_invite_accept_result.dart';
import '../../domain/entities/live_share_data.dart';
import '../models/send_live_like_request.dart';
import '../models/send_live_like_response.dart';
import '../models/send_live_comment_request.dart';
import '../models/send_live_comment_response.dart';
import '../models/get_live_comments_response.dart';
import '../models/guest_request_model.dart';
import '../models/invite_guest_model.dart';
import '../models/invite_live_guest_request.dart';
import '../models/invite_live_guest_response.dart';
import '../models/live_comment_settings_request_model.dart';
import '../models/live_comment_settings_response_model.dart';
import '../models/moderator_control_model.dart';
import '../models/moderator_list_response.dart';
import '../models/live_stats_model.dart';
import '../models/live_viewer_model.dart';
import '../models/live_summary_response_model.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/social_media_live_model.dart';
import 'live_remote_data_source.dart';

/// Remote data source implementation for social media live
class SocialMediaLiveRemoteDataSourceImpl
    implements SocialMediaLiveRemoteDataSource {
  SocialMediaLiveRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<SocialMediaLiveResponseModel> getAllSocialMediaLives({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      debugPrint('SocialMediaLiveRemoteDataSource: Fetching live streams');
      debugPrint('  - Page: $page, Limit: $limit');

      final response = await _dioClient.get(
        ApiEndpoints.getAllSocialMediaLives,
        queryParameters: {'page': page, 'limit': limit},
      );

      debugPrint('SocialMediaLiveRemoteDataSource: Response received');
      debugPrint('  - Status code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = response.data;

        if (data is Map<String, dynamic>) {
          final success = data['success'];
          if (success is bool && success) {
            final result = SocialMediaLiveResponseModel.fromJson(data);
            debugPrint(
              'SocialMediaLiveRemoteDataSource: Parsed ${result.data.length} live streams',
            );
            return result;
          }
        }

        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to fetch live streams',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      debugPrint(
        'SocialMediaLiveRemoteDataSource: DioException - ${e.message}',
      );
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        throw ServerException(
          e.response?.data?['message'] as String? ??
              e.message ??
              'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e) {
      debugPrint('SocialMediaLiveRemoteDataSource: Exception - $e');
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<InviteLiveGuestResponseModel> inviteLiveGuests({
    required String liveId,
    required InviteLiveGuestRequestModel request,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.inviteLiveGuests(liveId),
        data: request.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final model = InviteLiveGuestResponseModel.fromJson(response.data);
        if (!model.success) {
          throw ServerException(
            model.message.isNotEmpty
                ? model.message
                : 'Failed to invite guests',
            statusCode: response.statusCode,
          );
        }
        return model;
      }

      throw ServerException(
        'Failed to invite guests',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? "Network error");
      }

      throw ServerException(
        e.response?.data?['message'] ?? e.message ?? "Server Error",
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<int> updateGuestLimit({
    required String liveId,
    required int maxGuestSlots,
  }) async {
    try {
      final response = await _dioClient.patch(
        ApiEndpoints.updateGuestLimit(liveId),
        data: {'maxGuestSlots': maxGuestSlots},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final success = data is Map<String, dynamic> ? data['success'] : null;
        if (success == false) {
          throw ServerException(
            data['message']?.toString() ?? 'Failed to update guest limit',
            statusCode: response.statusCode,
          );
        }
        final innerData = data is Map<String, dynamic> ? data['data'] : null;
        final updated = innerData is Map ? innerData['maxGuestSlots'] : null;
        return updated is int ? updated : maxGuestSlots;
      }

      throw ServerException(
        'Failed to update guest limit',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['message'] ?? e.message ?? 'Server Error',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> inviteLiveGuest({
    required String liveId,
    required String userId,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.inviteLiveGuests(liveId),
        data: {
          'userIds': [userId],
        },
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException(
          'Failed to invite guest',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['message'] ?? e.message ?? 'Failed to invite guest',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<GuestInviteAcceptResult> acceptLiveGuestInvite({
    required String liveId,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.acceptLiveGuestInvite(liveId),
      );
      final body = response.data;
      final data = body is Map<String, dynamic> ? body['data'] : null;
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          data is Map<String, dynamic>) {
        final result = GuestInviteAcceptResult.fromJson(data);
        if (result.token.isNotEmpty &&
            result.channelName.isNotEmpty &&
            result.appId.isNotEmpty &&
            result.uid > 0) {
          return result;
        }
      }
      throw ServerException(
        'Invalid guest invitation credentials',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['message'] ??
            e.message ??
            'Failed to accept guest invitation',
        statusCode: e.response?.statusCode,
        code: e.response?.data?['errors']?['code'] as String?,
      );
    }
  }

  @override
  Future<void> declineLiveGuestInvite({required String liveId}) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.declineLiveGuestInvite(liveId),
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException(
          'Failed to decline guest invitation',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['message'] ??
            e.message ??
            'Failed to decline guest invitation',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<LiveViewerResponseModel> getLiveAudience(String liveId) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getLiveAudience(liveId),
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data is Map<String, dynamic>) {
          return LiveViewerResponseModel.fromJson(data);
        }

        throw const ServerException('Invalid response format');
      }

      throw ServerException(
        'Failed to fetch viewers',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Audience endpoint not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        throw ServerException(
          e.response?.data?['message'] ?? e.message ?? 'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e) {
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }

      throw ServerException('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<void> removeLiveAudience({
    required String liveId,
    required String userId,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.removeLiveAudience(liveId),
        data: {"userId": userId},
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException(
          'Failed to remove viewer',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        final message =
            e.response?.data?['message'] as String? ??
            'Remove viewer endpoint not found';
        throw NotFoundException(message);
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        throw ServerException(
          e.response?.data?['message'] ?? e.message ?? 'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e) {
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }

      throw ServerException('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<LiveStatsResponseModel> getLiveStats(String liveId) async {
    try {
      final response = await _dioClient.get(ApiEndpoints.getLiveStats(liveId));

      if (response.statusCode == 200) {
        final data = response.data;

        if (data is Map<String, dynamic>) {
          return LiveStatsResponseModel.fromJson(data);
        }

        throw const ServerException('Invalid response format');
      }

      throw ServerException(
        'Failed to fetch live stats',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Live stats endpoint not found');
      }

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      }

      throw ServerException(
        e.response?.data?['message'] ?? e.message ?? 'Server error occurred',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }

      throw ServerException('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<SocialMediaLiveModel> getSocialMediaLive(String liveId) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getSocialMediaLiveByMongoId(liveId),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return SocialMediaLiveModel.fromJson(data['data']);
        }
        throw const ServerException('Invalid response format');
      }

      throw ServerException(
        'Failed to fetch live info',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Live not found');
      }
      throw ServerException(
        e.response?.data?['message'] ?? e.message ?? 'Server error occurred',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is ServerException || e is NetworkException) rethrow;
      throw ServerException(e.toString());
    }
  }

  @override
  Future<LiveSummaryResponseModel> getSocialMediaLiveSummary(
    dynamic liveId,
  ) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getSocialMediaLiveSummary(liveId),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return LiveSummaryResponseModel.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      }

      throw ServerException(
        'Failed to fetch live summary',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['message'] ?? e.message ?? 'Server error occurred',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is ServerException || e is NetworkException) rethrow;
      throw ServerException(e.toString());
    }
  }

  @override
  Future<bool> saveSocialMediaLive(String liveId) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.saveSocialMediaLive(liveId),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['message'] ?? e.message ?? 'Failed to save live',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<bool> toggleHighlightLive(String liveId) async {
    try {
      final response = await _dioClient.patch(
        ApiEndpoints.highlightSocialMediaLive(liveId),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['message'] ??
            e.message ??
            'Failed to highlight live',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<SocialMediaLiveModel?> deleteSocialMediaLive(int liveId) async {
    try {
      final response = await _dioClient.delete(
        ApiEndpoints.deleteSocialMediaLive(liveId),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['success'] == true) {
          return SocialMediaLiveModel.fromJson(data['data']);
        }
      }
      return null;
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['message'] ?? e.message ?? 'Server error occurred',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is ServerException || e is NetworkException) rethrow;
      throw ServerException(e.toString());
    }
  }

  @override
  Future<List<InviteGuestModel>> getInviteGuestList({
    required String liveId,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getInviteGuestList(liveId),
      );

      if (response.statusCode == 200) {
        final json = response.data;

        return (json["data"] as List)
            .map((e) => InviteGuestModel.fromJson(e))
            .toList();
      }

      throw ServerException(
        "Unable to load guest list",
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkException(e.message ?? "Network Error");
      }

      throw ServerException(
        e.response?.data?["message"] ?? e.message ?? "Server Error",
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<List<GuestRequestModel>> getGuestRequests({
    required String liveId,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getGuestRequests(liveId),
      );

      if (response.statusCode == 200) {
        final json = response.data;

        return (json["data"] as List)
            .map((e) => GuestRequestModel.fromJson(e))
            .toList();
      }

      throw ServerException(
        "Unable to load requests",
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkException(e.message ?? "Network Error");
      }

      throw ServerException(
        e.response?.data?["message"] ?? e.message ?? "Server Error",
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> requestToJoinLive({required String liveId}) async {
    try {
      debugPrint('[LIVE_REMOTE][REQUEST_JOIN] Calling API for liveId: $liveId');
      final response = await _dioClient.post(
        ApiEndpoints.requestToJoinLive(liveId),
      );

      debugPrint(
        '[LIVE_REMOTE][REQUEST_JOIN] Response status: ${response.statusCode}',
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException(
          "Request failed",
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?["message"] ?? e.message ?? "Server Error",
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> acceptGuestRequest({
    required String liveId,
    required String userId,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.acceptGuestRequest(liveId),
        data: {"userId": userId},
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException("Accept failed", statusCode: response.statusCode);
      }
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?["message"] ?? e.message ?? "Server Error",
        statusCode: e.response?.statusCode,
        code: e.response?.data?["errors"]?["code"] as String?,
      );
    }
  }

  @override
  Future<void> rejectGuestRequest({
    required String liveId,
    required String userId,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.rejectGuestRequest(liveId),
        data: {"userId": userId},
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException("Reject failed", statusCode: response.statusCode);
      }
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?["message"] ?? e.message ?? "Server Error",
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> leaveCohost({required String liveId}) async {
    try {
      final response = await _dioClient.post(
        '/social/api/v2/SocialMedia_Live/guests/leave/$liveId',
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException(
          "Leave co-host failed",
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?["message"] ?? e.message ?? "Server Error",
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> removeCohost({
    required String liveId,
    required String userId,
  }) async {
    try {
      final response = await _dioClient.post(
        '/social/api/v2/SocialMedia_Live/guests/remove/$liveId',
        data: {"userId": userId},
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException(
          "Remove co-host failed",
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?["message"] ?? e.message ?? "Server Error",
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<ModeratorListResponse> getModerators({
    required String liveId,
    String? search,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getModerators(liveId, search: search),
      );

      if (response.statusCode == 200) {
        return ModeratorListResponse.fromJson(response.data["data"]);
      }

      throw ServerException(
        "Unable to fetch moderators",
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?["message"] ?? e.message ?? "Server Error",
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> inviteModerator({
    required String liveId,
    required String userId,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.inviteModerator(liveId),
        data: {"userId": userId},
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException(
          "Failed to invite moderator",
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkException(e.message ?? "Network Error");
      }

      throw ServerException(
        e.response?.data?["message"] ?? e.message ?? "Server Error",
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> acceptModeratorInvite({required String liveId}) async {
    await _respondToModeratorInvite(
      endpoint: ApiEndpoints.acceptModeratorInvite(liveId),
      failureMessage: 'Failed to accept moderator invitation',
    );
  }

  @override
  Future<void> declineModeratorInvite({required String liveId}) async {
    await _respondToModeratorInvite(
      endpoint: ApiEndpoints.declineModeratorInvite(liveId),
      failureMessage: 'Failed to decline moderator invitation',
    );
  }

  Future<void> _respondToModeratorInvite({
    required String endpoint,
    required String failureMessage,
  }) async {
    try {
      final response = await _dioClient.post(endpoint);
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException(failureMessage, statusCode: response.statusCode);
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkException(e.message ?? 'Network Error');
      }
      throw ServerException(
        e.response?.data?["message"] ?? e.message ?? failureMessage,
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> removeModerator({
    required String liveId,
    required String userId,
  }) async {
    try {
      final response = await _dioClient.delete(
        ApiEndpoints.removeModerator(liveId),
        data: {"userId": userId},
      );

      if (response.statusCode != 200) {
        throw ServerException(
          "Failed to remove moderator",
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkException(e.message ?? "Network Error");
      }

      throw ServerException(
        e.response?.data?["message"] ?? e.message ?? "Server Error",
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<ModeratorControlModel> getModeratorControls({
    required String liveId,
    required String userId,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.moderatorControlsList(liveId),
        data: {"userId": userId},
      );

      if (response.statusCode == 200) {
        final responseBody = response.data;
        if (responseBody is! Map<String, dynamic>) {
          throw const ServerException("Invalid moderator controls response");
        }

        final data = responseBody["data"];
        Map<String, dynamic>? moderatorData;

        if (data is Map<String, dynamic>) {
          moderatorData = data;
        } else if (data is List) {
          for (final item in data) {
            if (item is! Map<String, dynamic>) continue;
            if (item["userId"]?.toString() == userId) {
              moderatorData = item;
              break;
            }
          }
        }

        if (moderatorData == null) {
          throw const ServerException(
            "Moderator controls were not found for this user",
          );
        }

        if (moderatorData["status"]?.toString().toLowerCase() != "accepted") {
          throw const ServerException(
            "Moderator invitation has not been accepted",
          );
        }

        return ModeratorControlModel.fromJson(moderatorData);
      }

      throw ServerException(
        "Unable to fetch moderator controls",
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkException(e.message ?? "Network Error");
      }

      throw ServerException(
        e.response?.data?["message"] ?? e.message ?? "Server Error",
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> updateModeratorControls({
    required String liveId,
    required String userId,
    required ModeratorControlModel controls,
  }) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.moderatorControls(liveId, userId),
        data: controls.toJson(),
      );

      if (response.statusCode != 200) {
        throw ServerException(
          "Unable to update controls",
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw NetworkException(e.message ?? "Network Error");
      }

      throw ServerException(
        e.response?.data?["message"] ?? e.message ?? "Server Error",
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<LiveCommentSettingsResponseModel> updateLiveCommentSettings({
    required String liveId,
    required LiveCommentSettingsRequestModel request,
  }) async {
    try {
      debugPrint("");
      debugPrint("========== UPDATE LIVE SETTINGS ==========");
      debugPrint("Live ID : $liveId");
      debugPrint(
        "Endpoint : ${ApiEndpoints.updateLiveCommentSettings(liveId)}",
      );
      debugPrint("Request : ${request.toJson()}");

      final response = await _dioClient.patch(
        ApiEndpoints.updateLiveCommentSettings(liveId),
        data: request.toJson(),
      );

      debugPrint("Status Code : ${response.statusCode}");
      debugPrint("Response : ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final model = LiveCommentSettingsResponseModel.fromJson(response.data);

        debugPrint("Success : ${model.message}");
        debugPrint("=========================================");
        debugPrint("");

        return model;
      }

      throw ServerException(
        "Unable to update live settings",
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      debugPrint("");
      debugPrint("========== UPDATE LIVE SETTINGS ERROR ==========");
      debugPrint("Status : ${e.response?.statusCode}");
      debugPrint("Message : ${e.response?.data}");
      debugPrint("===============================================");
      debugPrint("");

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? "Network Error");
      }

      throw ServerException(
        e.response?.data?["message"] ?? e.message ?? "Server Error",
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      debugPrint("");
      debugPrint("========== UPDATE LIVE SETTINGS EXCEPTION ==========");
      debugPrint(e.toString());
      debugPrint("===================================================");
      debugPrint("");

      if (e is ServerException || e is NetworkException) {
        rethrow;
      }

      throw ServerException(e.toString());
    }
  }

  @override
  Future<SendLiveLikeResponse> sendLiveLike(SendLiveLikeRequest request) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.createLiveLike,
        data: request.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return SendLiveLikeResponse.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to send live like',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        throw ServerException(
          e.response?.data?['message'] as String? ??
              e.message ??
              'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e) {
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<SendLiveCommentResponse> sendLiveComment(
    SendLiveCommentRequest request,
  ) async {
    try {
      debugPrint(
        '[LIVE_COMMENT_REST][REQUEST] endpoint=${ApiEndpoints.createLiveComment} liveId=${request.socialMediaLiveId} messageLength=${request.commentText.length}',
      );
      final response = await _dioClient.post(
        ApiEndpoints.createLiveComment,
        data: request.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final result = SendLiveCommentResponse.fromJson(data);
          debugPrint(
            '[LIVE_COMMENT_REST][SUCCESS] status=${response.statusCode} commentId=${result.data?.id}',
          );
          return result;
        }
        throw const ServerException('Invalid response format');
      } else {
        debugPrint(
          '[LIVE_COMMENT_REST][ERROR] status=${response.statusCode} body=${response.data}',
        );
        throw ServerException(
          'Failed to send live comment',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      debugPrint(
        '[LIVE_COMMENT_REST][ERROR] status=${e.response?.statusCode} body=${e.response?.data}',
      );
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        throw ServerException(
          e.response?.data?['message'] as String? ??
              e.message ??
              'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e) {
      debugPrint('[LIVE_COMMENT_REST][EXCEPTION] error=$e');
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<GetLiveCommentsResponse> getAllLiveComments(int liveId) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getAllLiveComments(liveId),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return GetLiveCommentsResponse.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to fetch live comments',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw NetworkException(e.message ?? 'Network error occurred');
      } else {
        throw ServerException(
          e.response?.data?['message'] as String? ??
              e.message ??
              'Server error occurred',
          statusCode: e.response?.statusCode,
        );
      }
    } catch (e) {
      if (e is ServerException || e is NetworkException) {
        rethrow;
      }
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> giveVirtualCoin({
    required int liveId,
    required int virtualCoin,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.giveVirtualCoinToSocialMediaLive(liveId),
        data: {'virtualCoin': virtualCoin},
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException(
          'Failed to give virtual coin',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['message'] as String? ??
            e.message ??
            'Server error occurred',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<({String text, bool enabled})> sendLiveAnnouncement({
    required String liveId,
    required String text,
    required bool enabled,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.liveAnnouncement(liveId),
        data: {'text': text, 'enabled': enabled},
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException(
          'Failed to send live announcement',
          statusCode: response.statusCode,
        );
      }

      // Server is authoritative — e.g. it forces enabled:false whenever the
      // stored text is empty, which the client mirrors but shouldn't assume.
      final data = response.data;
      final body = data is Map<String, dynamic> && data['data'] is Map
          ? Map<String, dynamic>.from(data['data'] as Map)
          : const <String, dynamic>{};
      return (
        text: body['text']?.toString() ?? text,
        enabled: body['enabled'] is bool ? body['enabled'] as bool : enabled,
      );
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['message'] as String? ??
            e.message ??
            'Server error occurred',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<Map<String, dynamic>> getCoHostToken({
    required String liveId,
    required String userId,
  }) async {
    try {
      debugPrint(
        '[LIVE_REMOTE][COHOST_TOKEN] Fetching token for liveId: $liveId, userId: $userId',
      );
      final response = await _dioClient.post(
        ApiEndpoints.getCoHostToken(liveId),
      );

      debugPrint(
        '[LIVE_REMOTE][COHOST_TOKEN] Response status: ${response.statusCode}',
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data;
      }
      throw ServerException(
        'Failed to get co-host token',
        statusCode: response.statusCode,
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<String?> startCloudRecording({
    required String liveId,
    required String channelName,
    required int hostAgoraUid,
  }) async {
    try {
      final response = await _dioClient.post(
        '/social/api/v2/SocialMedia_Live/$liveId/recording/start',
        data: {
          'channelName': channelName,
          'hostAgoraUid': hostAgoraUid,
          'mode': 'composite',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data['data']?['recordingId']?.toString();
      }
      return null;
    } catch (e) {
      debugPrint('[LIVE_REMOTE][START_RECORDING_ERROR] error=$e');
      return null;
    }
  }

  @override
  Future<bool> stopCloudRecording({required String liveId}) async {
    try {
      final response = await _dioClient.post(
        '/social/api/v2/SocialMedia_Live/$liveId/recording/stop',
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint('[LIVE_REMOTE][STOP_RECORDING_ERROR] error=$e');
      return false;
    }
  }

  @override
  Future<void> sendLiveGift({
    required String liveId,
    required String giftId,
    required int quantity,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.sendLiveGift(liveId),
        data: {'giftId': giftId, 'quantity': quantity},
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException(
          'Failed to send live gift',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['message'] as String? ??
            e.message ??
            'Server error occurred',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Future<bool> publishLiveReplay({
    required String liveId,
    String? localFilePath,
    String? title,
    String? description,
  }) async {
    try {
      dynamic data;
      String endpoint;

      if (localFilePath != null && localFilePath.isNotEmpty) {
        final file = File(localFilePath);
        if (!await file.exists()) {
          debugPrint(
            '[LIVE_REMOTE][PUBLISH_ERROR] local file not found at $localFilePath',
          );
          return false;
        }

        endpoint = '/social/api/v2/SocialMedia_Live/$liveId/recording';
        data = FormData.fromMap({
          'file': await MultipartFile.fromFile(localFilePath),
          if (title != null) 'title': title,
          if (description != null) 'description': description,
        });
      } else {
        endpoint = '/social/api/v2/SocialMedia_Live/$liveId/recording/publish';
        data = {
          'publish': true,
          if (title != null) 'title': title,
          if (description != null) 'description': description,
        };
      }

      final response = await _dioClient.post(endpoint, data: data);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data['success'] == true;
      }
      return false;
    } catch (e) {
      debugPrint('[LIVE_REMOTE][PUBLISH_ERROR] error=$e');
      return false;
    }
  }

  @override
  Future<bool> discardLiveRecording({required String liveId}) async {
    try {
      final response = await _dioClient.delete(
        ApiEndpoints.deleteSocialMediaLiveByMongoId(liveId),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint('Error discarding live recording: $e');
      return false;
    }
  }

  @override
  Future<LiveRecordingStatus> getLiveRecordingStatus(String liveId) async {
    try {
      final response = await _dioClient.get(
        '/social/api/v2/SocialMedia_Live/$liveId/recording',
      );

      if (response.statusCode == 200) {
        final data = response.data['data'];
        if (data != null) {
          final recording = LiveRecordingModel.fromJson(data);
          return recording.status;
        }
      }
      return LiveRecordingStatus.none;
    } catch (e) {
      debugPrint('Error getting live recording status: $e');
      return LiveRecordingStatus.none;
    }
  }

  @override
  Future<String?> fetchLiveDownloadUrl(String liveId) async {
    try {
      final response = await _dioClient.get(
        '/social/api/v2/SocialMedia_Live/$liveId/recording',
      );

      if (response.statusCode == 200) {
        final data = response.data['data'];
        if (data != null) {
          final recording = LiveRecordingModel.fromJson(data);
          return recording.playbackUrl;
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching live download URL: $e');
      return null;
    }
  }

  @override
  Future<SocialMediaLiveResponseModel> getHighlightedLives({
    required String userId,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getHighlightedLives(userId),
        queryParameters: {'page': page, 'limit': limit},
      );

      if (response.statusCode == 200) {
        return SocialMediaLiveResponseModel.fromJson(response.data);
      }

      throw ServerException(
        'Failed to fetch highlighted lives',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['message'] ??
            e.message ??
            'Failed to fetch highlighted lives',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<SocialMediaLiveResponseModel> getSavedLives({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getSavedLivesByAuth,
        queryParameters: {'page': page, 'limit': limit},
      );

      if (response.statusCode == 200) {
        return SocialMediaLiveResponseModel.fromJson(response.data);
      }

      throw ServerException(
        'Failed to fetch saved lives',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['message'] ??
            e.message ??
            'Failed to fetch saved lives',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<LiveShareData> shareSocialMediaLive(String liveId) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.shareSocialMediaLive(liveId),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data['data'];
        if (data != null) {
          return LiveShareData.fromJson(data);
        }
      }
      throw const ServerException('Failed to generate live share link');
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data?['message'] ??
            e.message ??
            'Failed to generate live share link',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
