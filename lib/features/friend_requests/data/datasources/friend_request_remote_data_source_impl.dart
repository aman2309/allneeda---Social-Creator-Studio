import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/friend_model.dart';
import '../models/friend_request_model.dart';
import 'friend_request_remote_data_source.dart';

/// Friend request remote data source implementation
class FriendRequestRemoteDataSourceImpl
    implements FriendRequestRemoteDataSource {
  FriendRequestRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<FriendRequestResponseModel> getFriendRequestsByAuth() async {
    try {
      final response = await _dioClient.get(
        ApiEndpoints.getFriendRequestsByAuth,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return FriendRequestResponseModel.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to get friend requests',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Friend requests endpoint not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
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
      throw ServerException('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<void> sendFriendRequest(String receiverId) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.sendFriendRequest,
        data: {
          'receiverId': receiverId,
        },
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerException(
          'Failed to send friend request',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Send friend request endpoint not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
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
      throw ServerException('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<void> acceptFriendRequest(String id) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.acceptFriendRequest(id),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException(
          'Failed to accept friend request',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Accept friend request endpoint not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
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
      throw ServerException('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<void> rejectFriendRequest(String id) async {
    try {
      final response = await _dioClient.put(
        ApiEndpoints.rejectFriendRequest(id),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException(
          'Failed to reject friend request',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Reject friend request endpoint not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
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
      throw ServerException('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<FriendsResponseModel> getAllFriends({String? search}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final response = await _dioClient.get(
        ApiEndpoints.getAllFriends,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return FriendsResponseModel.fromJson(data);
        }
        throw const ServerException('Invalid response format');
      } else {
        throw ServerException(
          'Failed to get friends',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Get friends endpoint not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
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
      throw ServerException('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<void> removeFriend(String userId) async {
    try {
      final response = await _dioClient.delete(
        ApiEndpoints.removeFriend(userId),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException(
          'Failed to remove friend',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const NotFoundException('Remove friend endpoint not found');
      } else if (e.type == DioExceptionType.connectionTimeout ||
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
      throw ServerException('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<Map<String, dynamic>> followUser(String userId) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.followUser(userId),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          'Failed to follow user',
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
      throw ServerException('Unexpected error: ${e.toString()}');
    }
  }

  @override
  Future<Map<String, dynamic>> unfollowUser(String userId) async {
    try {
      final response = await _dioClient.post(
        ApiEndpoints.unfollowUser(userId),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(
          'Failed to unfollow user',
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
      throw ServerException('Unexpected error: ${e.toString()}');
    }
  }
}
