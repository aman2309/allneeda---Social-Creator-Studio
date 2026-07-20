import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';

/// TikTok OAuth + connection persistence for cross-posting.
///
/// Connect: `generateTiktokAuthUrl` → OAuth → `verifyTiktokToken` → save connection.
/// Publish: `postToTiktok` (bundle.social) or Reel `shareTo: ["tiktok"]`.
class CrossPostingTiktokService {
  CrossPostingTiktokService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  static const String _tag = 'TIKTOK';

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

  /// Backend may return `success: true` while `data` holds TikTok OAuth errors.
  static void _throwIfNestedOAuthError(dynamic body) {
    if (body is! Map) return;
    final data = body['data'];
    if (data is! Map) return;
    final error = data['error']?.toString();
    if (error == null || error.isEmpty) return;
    final description = data['error_description']?.toString();
    throw Exception(description?.isNotEmpty == true ? description! : error);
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

  static bool _connectionRowHasAccessToken(Map<String, dynamic> row) {
    final token =
        row['accessToken']?.toString() ?? row['access_token']?.toString();
    return token != null && token.isNotEmpty;
  }

  static String? _connectionRowId(Map<String, dynamic> row) {
    return row['_id']?.toString() ?? row['id']?.toString();
  }

  /// Opens TikTok OAuth (`allneeda://tiktok-auth?code=...` callback).
  Future<Uri> authenticate() async {
    _log('[STEP 1] generateTiktokAuthUrl — start');
    final authUrl = await fetchAuthUrl();
    _log(
      '[STEP 2] open TikTok OAuth — authUrl host=${Uri.tryParse(authUrl)?.host}',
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

  /// `GET /api/v2/crossPosting/generateTiktokAuthUrl`
  Future<String> fetchAuthUrl() async {
    final endpoint = ApiEndpoints.crossPostingV2GenerateTiktokAuthUrl;
    _log('[STEP 1] GET $endpoint');

    final response = await _dio.get(endpoint);
    _log('[STEP 1] status=${response.statusCode} body=${response.data}');

    final authUrl = ApiEndpoints.parseTiktokOAuthAuthUrl(response.data);
    if (authUrl == null || authUrl.isEmpty) {
      _log('[STEP 1] FAILED — authUrl not found in response');
      throw Exception('Auth URL not found from backend');
    }
    _log('[STEP 1] OK — authUrl parsed (host=${Uri.tryParse(authUrl)?.host})');
    return authUrl;
  }

  /// After OAuth redirect: verify code, save connection, return meta.
  Future<TiktokConnectionMeta> completeFromCallback({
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
    final code = callbackUri.queryParameters['code']?.trim();

    _log(
      '[STEP 4] callback flags => status=$status, '
      'code=${_redact(code, label: 'code')}, '
      'connectionId=$connectionId, userId=$callbackUserId',
    );

    if (code != null && code.isNotEmpty) {
      _log('[STEP 4] path=code → verify + save');
      return _verifySaveAndReturn(
        mongoUserId: mongoUserId,
        verifyBody: {'code': code},
      );
    }

    if (status == 'success' &&
        connectionId != null &&
        connectionId.isNotEmpty) {
      _log('[STEP 4] path=pre-saved — connectionId=$connectionId');
      final meta = TiktokConnectionMeta(
        userId: callbackUserId ?? mongoUserId,
        connectionId: connectionId,
      );
      _logSuccess(meta);
      return meta;
    }

    _log('[STEP 4] FAILED — no code or connectionId in callback');
    throw Exception('TikTok authorization code not found in callback');
  }

  Future<TiktokConnectionMeta> _verifySaveAndReturn({
    required String mongoUserId,
    required Map<String, dynamic> verifyBody,
  }) async {
    final verifyEndpoint = ApiEndpoints.crossPostingV2VerifyTiktokToken;
    _log('[STEP 5] POST $verifyEndpoint');
    _log('[STEP 5] body=${_redactJsonMap(verifyBody)}');

    final verifyResponse = await _dio.post(
      verifyEndpoint,
      data: verifyBody,
      options: Options(headers: {'Content-Type': 'application/json'}),
    );

    _log('[STEP 5] status=${verifyResponse.statusCode}');
    _log('[STEP 5] response=${_redactResponseBody(verifyResponse.data)}');

    _throwIfNestedOAuthError(verifyResponse.data);

    if (!ApiEndpoints.isApiSuccessResponse(verifyResponse.data)) {
      final msg = verifyResponse.data is Map
          ? verifyResponse.data['message']?.toString()
          : null;
      _log('[STEP 5] FAILED — $msg');
      throw Exception(msg ?? 'TikTok verification failed');
    }
    _log('[STEP 5] OK — verify success');

    final verified = ApiEndpoints.parseTiktokVerifyResponse(
      verifyResponse.data,
    );
    _log(
      '[STEP 5] parsed => openId=${verified?.openId}, '
      '${_redact(verified?.accessToken, label: 'accessToken')}, '
      '${_redact(verified?.refreshToken, label: 'refreshToken')}, '
      'scope=${verified?.scope}',
    );

    final accessToken = verified?.accessToken;
    if (accessToken == null || accessToken.isEmpty) {
      _log('[STEP 5] FAILED — access token missing after verify');
      throw Exception('TikTok access token missing after verification');
    }

    final openId = verified?.openId;
    if (openId == null || openId.isEmpty) {
      _log('[STEP 5] FAILED — open_id missing after verify');
      throw Exception(
        'TikTok open_id missing after verification. '
        'Check verifyTiktokToken response shape.',
      );
    }

    final refreshToken = verified?.refreshToken;
    final scope = verified?.scope;

    _log('[STEP 6] GET connections — check existing TikTok row');
    final existingRow = await _findTiktokConnection(mongoUserId);
    if (existingRow != null) {
      _logConnectionRow(existingRow);
      if (_connectionRowHasAccessToken(existingRow)) {
        _log('[STEP 6] existing row has accessToken — will refresh tokens');
      } else {
        _log('[STEP 6] existing row missing accessToken — will save tokens');
      }
    } else {
      _log('[STEP 6] no existing TikTok connection — will create');
    }

    final existingId = existingRow != null
        ? _connectionRowId(existingRow)
        : null;

    final saveEndpoint = ApiEndpoints.crossPostingConnections;
    final savePayload = <String, dynamic>{
      'userId': mongoUserId,
      'platform': 'tiktok',
      'externalUserId': openId,
      'accountName': 'TikTok',
      'accessToken': accessToken,
      'access_token': accessToken,
      if (refreshToken != null && refreshToken.isNotEmpty) ...{
        'refreshToken': refreshToken,
        'refresh_token': refreshToken,
      },
      if (scope != null && scope.isNotEmpty) 'scope': scope,
      'status': 'active',
      if (existingId != null && existingId.isNotEmpty)
        'connectionId': existingId,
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

    final saveStatus = saveResponse.statusCode;
    if (saveStatus != 200 && saveStatus != 201) {
      final msg = saveResponse.data is Map
          ? saveResponse.data['message']?.toString()
          : null;
      _log('[STEP 7] FAILED — HTTP $saveStatus $msg');
      throw Exception(msg ?? 'Failed to save TikTok connection');
    }
    if (saveResponse.data is Map && saveResponse.data['success'] == false) {
      final msg = saveResponse.data['message']?.toString();
      _log('[STEP 7] FAILED — $msg');
      throw Exception(msg ?? 'Failed to save TikTok connection');
    }

    final savedId = ApiEndpoints.parseSavedConnectionId(saveResponse.data);
    _log('[STEP 7] parsed connectionId=$savedId');

    _log('[STEP 8] GET connections — refresh after save');
    final tiktokRow =
        await _findTiktokConnection(mongoUserId) ??
        {
          '_id': savedId ?? existingId,
          'platform': 'tiktok',
          'externalUserId': openId,
          'accountName': 'TikTok',
          'accessToken': accessToken,
          if (refreshToken != null && refreshToken.isNotEmpty)
            'refreshToken': refreshToken,
        };

    if (tiktokRow.containsKey('platform')) {
      _logConnectionRow(tiktokRow);
      if (!_connectionRowHasAccessToken(tiktokRow)) {
        _log(
          '[STEP 8] note — GET connections may omit tokens; '
          'tokens were sent on save',
        );
      }
    }

    final meta = _metaFromConnectionRow(mongoUserId, tiktokRow);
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
      'hasAccessToken=${_connectionRowHasAccessToken(row)}',
    );
  }

  void _logSuccess(TiktokConnectionMeta meta) {
    _log(
      '[DONE] TikTok connected => connectionId=${meta.connectionId}, '
      'externalUserId=${meta.externalUserId}',
    );
  }

  Future<Map<String, dynamic>?> _findTiktokConnection(
    String mongoUserId,
  ) async {
    final connections = await fetchConnections(mongoUserId);
    if (connections == null) return null;
    for (final row in connections) {
      final platform = ApiEndpoints.normalizeCrossPostingPlatformId(
        row['platform']?.toString(),
      );
      if (platform == 'tiktok') {
        return row;
      }
    }
    return null;
  }

  TiktokConnectionMeta _metaFromConnectionRow(
    String mongoUserId,
    Map<String, dynamic> row,
  ) {
    return TiktokConnectionMeta(
      userId: mongoUserId,
      connectionId: row['_id']?.toString() ?? row['id']?.toString(),
      externalUserId: row['externalUserId']?.toString(),
      accountName: row['accountName']?.toString(),
    );
  }

  Future<List<Map<String, dynamic>>?> fetchConnections(
    String mongoUserId,
  ) async {
    final url = '${ApiEndpoints.crossPostingConnections}/$mongoUserId';
    _log('GET $url');

    final response = await _dio.get(url);
    _log('GET connections status=${response.statusCode}');

    final list = ApiEndpoints.parseCrossPostingConnections(response.data);
    if (list == null) return null;
    return list
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}

class TiktokConnectionMeta {
  const TiktokConnectionMeta({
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
