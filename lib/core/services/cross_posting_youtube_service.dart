import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';

/// YouTube OAuth + connection persistence for cross-posting.
class CrossPostingYoutubeService {
  CrossPostingYoutubeService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  static const String _tag = 'YOUTUBE';

  static void _log(String message) => debugPrint('$_tag $message');

  static String _redact(String? value, {String label = 'token'}) {
    if (value == null || value.isEmpty) return '$label=(empty)';
    if (value.length <= 8) return '$label=***(${value.length} chars)';
    return '$label=${value.substring(0, 4)}...${value.substring(value.length - 4)} (${value.length} chars)';
  }

  static Map<String, String> _redactQueryParams(Map<String, String> params) {
    const sensitive = {
      'accessToken',
      'access_token',
      'refreshToken',
      'refresh_token',
      'code',
    };
    return params.map((key, value) {
      if (sensitive.contains(key)) {
        return MapEntry(key, _redact(value, label: key));
      }
      return MapEntry(key, value);
    });
  }

  static dynamic _redactResponseBody(dynamic body) {
    if (body is Map) {
      return _redactJsonMap(Map<String, dynamic>.from(body));
    }
    return body;
  }

  static Map<String, dynamic> _redactJsonMap(Map<String, dynamic> data) {
    const sensitiveKeys = {
      'accessToken',
      'access_token',
      'refreshToken',
      'refresh_token',
      'code',
    };
    final out = <String, dynamic>{};
    for (final entry in data.entries) {
      final key = entry.key;
      final value = entry.value;
      if (sensitiveKeys.contains(key) && value is String) {
        out[key] = _redact(value, label: key);
      } else if (value is Map) {
        out[key] = _redactJsonMap(Map<String, dynamic>.from(value));
      } else {
        out[key] = value;
      }
    }
    return out;
  }

  /// Opens Google OAuth and returns the app callback [Uri].
  Future<Uri> authenticate() async {
    _log('[STEP 1] generateYoutubeAuthUrl — start');
    final authUrl = await fetchAuthUrl();
    _log(
      '[STEP 2] open Google OAuth — authUrl host=${Uri.tryParse(authUrl)?.host}',
    );
    final result = await FlutterWebAuth2.authenticate(
      url: authUrl,
      callbackUrlScheme: 'allneeda',
    );
    final callbackUri = Uri.parse(result);
    _logCallback(callbackUri);
    return callbackUri;
  }

  void _logCallback(Uri uri) {
    _log('[STEP 3] OAuth callback received');
    _log('  scheme=${uri.scheme} host=${uri.host} path=${uri.path}');
    _log('  queryParams=${_redactQueryParams(uri.queryParameters)}');
  }

  /// `GET /api/v2/crossPosting/generateYoutubeAuthUrl`
  Future<String> fetchAuthUrl() async {
    final endpoint = ApiEndpoints.crossPostingV2GenerateYoutubeAuthUrl;
    _log('[STEP 1] GET $endpoint');

    final response = await _dio.get(endpoint);
    _log('[STEP 1] status=${response.statusCode} body=${response.data}');

    final authUrl = ApiEndpoints.parseYoutubeOAuthAuthUrl(response.data);
    if (authUrl == null || authUrl.isEmpty) {
      _log('[STEP 1] FAILED — authUrl not found in response');
      throw Exception('Auth URL not found from backend');
    }
    _log('[STEP 1] OK — authUrl parsed (host=${Uri.tryParse(authUrl)?.host})');
    return authUrl;
  }

  /// After OAuth redirect: verify token, save connection, return channel meta.
  Future<YoutubeConnectionMeta> completeFromCallback({
    required Uri callbackUri,
    required String mongoUserId,
  }) async {
    _log('[STEP 4] completeFromCallback — userId=$mongoUserId');
    _logCallback(callbackUri);

    final error = callbackUri.queryParameters['error'];
    if (error != null && error.isNotEmpty) {
      _log('[STEP 4] FAILED — callback error=$error');
      throw Exception(callbackUri.queryParameters['message'] ?? error);
    }

    final status = callbackUri.queryParameters['status'];
    final callbackUserId = callbackUri.queryParameters['userId'];
    final connectionId = callbackUri.queryParameters['connectionId'];
    final accessToken = callbackUri.queryParameters['accessToken']?.trim();
    final refreshToken = callbackUri.queryParameters['refreshToken'];

    _log(
      '[STEP 4] callback flags => status=$status, '
      '${_redact(accessToken, label: 'accessToken')}, '
      '${_redact(refreshToken, label: 'refreshToken')}, '
      'connectionId=$connectionId, userId=$callbackUserId',
    );

    final callbackChannelId = _callbackChannelId(callbackUri);
    final callbackChannelName =
        callbackUri.queryParameters['accountName'] ??
        callbackUri.queryParameters['channelName'] ??
        callbackUri.queryParameters['channelTitle'];

    if (callbackChannelId != null) {
      _log(
        '[STEP 4] callback channelId=$callbackChannelId name=$callbackChannelName',
      );
    }

    final tokenForVerify = accessToken;
    if (tokenForVerify != null && tokenForVerify.isNotEmpty) {
      _log('[STEP 4] path=accessToken → verify + save');
      return _verifySaveAndReturn(
        mongoUserId: mongoUserId,
        verifyBody: {'accessToken': tokenForVerify},
        refreshToken: refreshToken,
        fallbackAccessToken: tokenForVerify,
        fallbackChannelId: callbackChannelId,
        fallbackChannelName: callbackChannelName,
      );
    }

    final code = callbackUri.queryParameters['code'];
    if (code != null && code.isNotEmpty) {
      _log('[STEP 4] path=code → verify + save');
      return _verifySaveAndReturn(
        mongoUserId: mongoUserId,
        verifyBody: {'code': code},
        refreshToken: refreshToken,
        fallbackChannelId: callbackChannelId,
        fallbackChannelName: callbackChannelName,
      );
    }

    if (status == 'success' &&
        connectionId != null &&
        connectionId.isNotEmpty) {
      _log(
        '[STEP 4] path=pre-saved — connectionId=$connectionId (skip verify/save)',
      );
      final meta = YoutubeConnectionMeta(
        userId: callbackUserId ?? mongoUserId,
        connectionId: connectionId,
      );
      _logSuccess(meta);
      return meta;
    }

    _log('[STEP 4] FAILED — no accessToken, code, or connectionId in callback');
    throw Exception('Authorization token not found in callback');
  }

  String? _callbackChannelId(Uri uri) {
    return uri.queryParameters['externalUserId'] ??
        uri.queryParameters['channelId'] ??
        uri.queryParameters['youtubeChannelId'];
  }

  Future<YoutubeConnectionMeta> _verifySaveAndReturn({
    required String mongoUserId,
    required Map<String, dynamic> verifyBody,
    String? refreshToken,
    String? fallbackAccessToken,
    String? fallbackChannelId,
    String? fallbackChannelName,
  }) async {
    final verifyEndpoint = ApiEndpoints.crossPostingV2VerifyYoutubeToken;
    _log('[STEP 5] POST $verifyEndpoint');
    _log('[STEP 5] body=${_redactJsonMap(verifyBody)}');

    final verifyResponse = await _dio.post(
      verifyEndpoint,
      data: verifyBody,
      options: Options(headers: {'Content-Type': 'application/json'}),
    );

    _log('[STEP 5] status=${verifyResponse.statusCode}');
    _log('[STEP 5] response=${_redactResponseBody(verifyResponse.data)}');

    if (!ApiEndpoints.isApiSuccessResponse(verifyResponse.data)) {
      final msg = verifyResponse.data is Map
          ? verifyResponse.data['message']?.toString()
          : null;
      _log('[STEP 5] FAILED — $msg');
      throw Exception(msg ?? 'YouTube verification failed');
    }
    _log('[STEP 5] OK — verify success');

    _log('[STEP 6] GET connections — check if backend already saved');
    final existingAfterVerify = await _findYoutubeConnection(mongoUserId);
    if (existingAfterVerify != null) {
      _log('[STEP 6] OK — YouTube connection already in DB');
      _logConnectionRow(existingAfterVerify);
      final meta = _metaFromConnectionRow(mongoUserId, existingAfterVerify);
      _logSuccess(meta);
      return meta;
    }
    _log('[STEP 6] no existing YouTube connection — will save');

    final verified = ApiEndpoints.parseYoutubeVerifyResponse(
      verifyResponse.data,
    );
    _log(
      '[STEP 5] parsed => externalUserId=${verified?.externalUserId}, '
      'accountName=${verified?.accountName}, '
      '${_redact(verified?.accessToken, label: 'verify.accessToken')}, '
      '${_redact(verified?.refreshToken, label: 'verify.refreshToken')}',
    );

    final accessToken =
        verified?.accessToken ??
        fallbackAccessToken ??
        verifyBody['accessToken']?.toString();
    if (accessToken == null || accessToken.isEmpty) {
      _log('[STEP 5] FAILED — access token missing after verify');
      throw Exception('YouTube access token missing after verification');
    }

    final resolvedRefresh = refreshToken ?? verified?.refreshToken;
    var externalUserId = verified?.externalUserId ?? fallbackChannelId;
    var accountName =
        verified?.accountName ?? fallbackChannelName ?? 'YouTube Channel';

    if (externalUserId == null || externalUserId.isEmpty) {
      _log(
        '[STEP 7] FAILED — channel id missing | '
        'externalUserId=$externalUserId, accountName=$accountName, '
        '${_redact(resolvedRefresh, label: 'refreshToken')}',
      );
      throw Exception(
        'YouTube channel id missing after verification. '
        'Check verifyYoutubeToken response shape.',
      );
    }

    final saveEndpoint = ApiEndpoints.crossPostingConnections;
    final savePayload = <String, dynamic>{
      'userId': mongoUserId,
      'platform': 'youtube',
      'externalUserId': externalUserId,
      'accountName': accountName,
      'accessToken': accessToken,
      if (resolvedRefresh != null && resolvedRefresh.isNotEmpty)
        'refreshToken': resolvedRefresh,
      'status': 'active',
    };

    _log('[STEP 7] POST $saveEndpoint');
    _log('[STEP 7] body=${_redactJsonMap(savePayload)}');

    final saveResponse = await _dio.post(
      saveEndpoint,
      data: savePayload,
      options: Options(headers: {'Content-Type': 'application/json'}),
    );

    _log('[STEP 7] status=${saveResponse.statusCode}');
    _log('[STEP 7] response=${_redactResponseBody(saveResponse.data)}');

    final savedId = ApiEndpoints.parseSavedConnectionId(saveResponse.data);
    _log('[STEP 7] parsed connectionId=$savedId');

    _log('[STEP 8] GET connections — refresh after save');
    final youtubeRow =
        await _findYoutubeConnection(mongoUserId) ??
        {
          if (savedId != null) '_id': savedId,
          'externalUserId': externalUserId,
          'accountName': accountName,
        };

    if (youtubeRow.containsKey('platform')) {
      _logConnectionRow(youtubeRow);
    }

    final meta = _metaFromConnectionRow(mongoUserId, youtubeRow);
    _logSuccess(meta);
    return meta;
  }

  void _logConnectionRow(Map<String, dynamic> row) {
    _log(
      '  connection => id=${row['_id'] ?? row['id']}, '
      'platform=${row['platform']}, '
      'externalUserId=${row['externalUserId']}, '
      'accountName=${row['accountName']}, '
      'status=${row['status']}, '
      '${_redact(row['accessToken']?.toString(), label: 'accessToken')}, '
      '${_redact(row['refreshToken']?.toString(), label: 'refreshToken')}',
    );
  }

  void _logSuccess(YoutubeConnectionMeta meta) {
    _log(
      '[DONE] YouTube connected => connectionId=${meta.connectionId}, '
      'externalUserId=${meta.externalUserId}, accountName=${meta.accountName}',
    );
  }

  Future<Map<String, dynamic>?> _findYoutubeConnection(
    String mongoUserId,
  ) async {
    final connections = await fetchConnections(mongoUserId);
    if (connections == null) {
      _log('[STEP 6/8] connections list=null');
      return null;
    }
    _log('[STEP 6/8] connections count=${connections.length}');
    for (final row in connections) {
      if (row['platform']?.toString().toLowerCase() == 'youtube') {
        return row;
      }
    }
    return null;
  }

  YoutubeConnectionMeta _metaFromConnectionRow(
    String mongoUserId,
    Map<String, dynamic> row,
  ) {
    return YoutubeConnectionMeta(
      userId: mongoUserId,
      connectionId: row['_id']?.toString() ?? row['id']?.toString(),
      externalUserId: row['externalUserId']?.toString(),
      accountName: row['accountName']?.toString(),
    );
  }

  /// `GET /cross-posting/api/social/connections/:userId`
  Future<List<Map<String, dynamic>>?> fetchConnections(
    String mongoUserId,
  ) async {
    final url = '${ApiEndpoints.crossPostingConnections}/$mongoUserId';
    _log('GET $url');

    final response = await _dio.get(url);
    _log('GET connections status=${response.statusCode}');
    _log('GET connections body=${_redactResponseBody(response.data)}');

    final list = ApiEndpoints.parseCrossPostingConnections(response.data);
    if (list == null) return null;
    return list
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}

class YoutubeConnectionMeta {
  const YoutubeConnectionMeta({
    required this.userId,
    this.connectionId,
    this.externalUserId,
    this.accountName,
  });

  final String? userId;
  final String? connectionId;
  final String? externalUserId;
  final String? accountName;

  bool get isComplete => connectionId != null && connectionId!.isNotEmpty;
}
