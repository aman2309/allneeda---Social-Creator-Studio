import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/network/dio_client.dart';
import 'package:mr_amani_customer_app/features/chat/data/datasources/chat_remote_data_source_impl.dart';

void main() {
  test('conversation history sends page, limit, and trimmed search', () async {
    final client = _RecordingDioClient({
      'success': true,
      'data': <Map<String, dynamic>>[],
    });
    final source = ChatRemoteDataSourceImpl(client);

    await source.getConversations(
      currentUserId: 12,
      page: 3,
      limit: 20,
      search: '  jane  ',
    );

    expect(client.lastPath, ApiEndpoints.chatConversations);
    expect(client.lastQuery, {
      'page': 3,
      'limit': 20,
      'archived': false,
      'search': 'jane',
    });
  });

  test('message history sends pagination contract', () async {
    final client = _RecordingDioClient({
      'success': true,
      'data': <Map<String, dynamic>>[],
    });
    final source = ChatRemoteDataSourceImpl(client);

    await source.getMessages(conversationId: 7, page: 4, limit: 30);

    expect(client.lastPath, ApiEndpoints.chatMessageHistory(7));
    expect(client.lastQuery, {'page': 4, 'limit': 30});
  });

  test(
    'group membership update reuses group API with conversation ID',
    () async {
      final client = _RecordingDioClient({
        'success': true,
        'data': {'Conversation_id': 7, 'type': 'group', 'groupName': 'Team'},
      });
      final source = ChatRemoteDataSourceImpl(client);

      await source.addGroupMembers(
        conversationId: 7,
        groupName: ' Team ',
        participantIds: [20, 21],
        currentUserId: 12,
      );

      expect(client.lastPath, ApiEndpoints.chatGroups);
      expect(client.lastData, {
        'conversationId': 7,
        'name': 'Team',
        'participantIds': [20, 21],
      });
    },
  );

  test('message search sends query and pagination contract', () async {
    final client = _RecordingDioClient({
      'success': true,
      'data': <Map<String, dynamic>>[],
    });
    final source = ChatRemoteDataSourceImpl(client);

    await source.searchMessages(
      conversationId: 7,
      query: ' invoice ',
      page: 2,
      limit: 30,
    );

    expect(client.lastPath, ApiEndpoints.chatMessageSearch(7));
    expect(client.lastQuery, {'q': 'invoice', 'page': 2, 'limit': 30});
  });

  test('delete for me sends the self scope', () async {
    final client = _RecordingDioClient({'success': true, 'data': {}});
    final source = ChatRemoteDataSourceImpl(client);

    await source.deleteMessage(91, scope: 'self');

    expect(client.lastPath, ApiEndpoints.chatMessage(91));
    expect(client.lastQuery, {'scope': 'self'});
  });

  test('archive sends viewer state and keep behavior', () async {
    final client = _RecordingDioClient({'success': true, 'data': {}});
    final source = ChatRemoteDataSourceImpl(client);

    await source.setArchived(
      conversationId: 7,
      archived: true,
      keepArchivedOnNewMessage: true,
    );

    expect(client.lastPath, ApiEndpoints.chatConversationArchive(7));
    expect(client.lastData, {
      'archived': true,
      'keepArchivedOnNewMessage': true,
    });
  });
}

class _RecordingDioClient extends DioClient {
  _RecordingDioClient(this.responseBody) : super(Dio());

  final dynamic responseBody;
  String? lastPath;
  Map<String, dynamic>? lastQuery;
  dynamic lastData;

  Response<dynamic> _response(String path) => Response<dynamic>(
    requestOptions: RequestOptions(path: path),
    statusCode: 200,
    data: responseBody,
  );

  @override
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    lastPath = path;
    lastQuery = queryParameters;
    return _response(path);
  }

  @override
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    lastPath = path;
    lastData = data;
    return _response(path);
  }

  @override
  Future<Response> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    lastPath = path;
    lastData = data;
    lastQuery = queryParameters;
    return _response(path);
  }

  @override
  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    lastPath = path;
    lastData = data;
    lastQuery = queryParameters;
    return _response(path);
  }
}
