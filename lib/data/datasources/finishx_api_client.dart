import 'dart:convert';
import 'dart:io';

import '../../core/config/api_config.dart';
import 'local_storage_datasource.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.code,
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final String? code;
  final bool isNetworkError;

  @override
  String toString() => message;
}

/// Authenticated HTTP client for the FinishX Render backend API.
///
/// Persists JWT access/refresh tokens locally and transparently rotates
/// expired access tokens via `POST /auth/refresh`.
class FinishXApiClient {
  FinishXApiClient({required LocalStorageDataSource storage, String? baseUrl})
    : _storage = storage,
      baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final LocalStorageDataSource _storage;
  final String baseUrl;

  String? get accessToken =>
      _storage.readString(LocalStorageDataSource.keyAccessToken);

  String? get refreshToken =>
      _storage.readString(LocalStorageDataSource.keyRefreshToken);

  bool get hasSessionTokens => accessToken != null && accessToken!.isNotEmpty;

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.writeString(
      LocalStorageDataSource.keyAccessToken,
      accessToken,
    );
    await _storage.writeString(
      LocalStorageDataSource.keyRefreshToken,
      refreshToken,
    );
  }

  Future<void> clearTokens() async {
    await _storage.writeString(LocalStorageDataSource.keyAccessToken, null);
    await _storage.writeString(LocalStorageDataSource.keyRefreshToken, null);
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    return _request(
      method: 'POST',
      path: path,
      body: body,
      authenticated: authenticated,
    );
  }

  Future<Map<String, dynamic>> get(
    String path, {
    bool authenticated = true,
  }) async {
    return _request(method: 'GET', path: path, authenticated: authenticated);
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    return _request(
      method: 'PATCH',
      path: path,
      body: body,
      authenticated: authenticated,
    );
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    bool authenticated = true,
  }) async {
    return _request(
      method: 'DELETE',
      path: path,
      authenticated: authenticated,
    );
  }

  Future<Map<String, dynamic>> _request({
    required String method,
    required String path,
    Map<String, dynamic>? body,
    required bool authenticated,
    bool isRetryAfterRefresh = false,
  }) async {
    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = ApiConfig.connectTimeout;
      final normalizedPath = path.startsWith('/') ? path : '/$path';
      final uri = Uri.parse('$baseUrl$normalizedPath');
      final request = await client
          .openUrl(method, uri)
          .timeout(ApiConfig.requestTimeout);

      request.headers.contentType = ContentType.json;
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');

      if (authenticated) {
        final token = accessToken;
        if (token != null && token.isNotEmpty) {
          request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
        }
      }

      if (body != null) {
        request.write(jsonEncode(body));
      }

      final response = await request.close().timeout(ApiConfig.requestTimeout);
      final rawBody = await response.transform(utf8.decoder).join();

      Map<String, dynamic> decoded = const {};
      if (rawBody.trim().isNotEmpty) {
        try {
          final parsed = jsonDecode(rawBody);
          if (parsed is Map<String, dynamic>) {
            decoded = parsed;
          }
        } catch (_) {
          // Non-JSON response body
        }
      }

      if (response.statusCode == 401 &&
          authenticated &&
          !isRetryAfterRefresh &&
          refreshToken != null) {
        final refreshed = await _tryRefreshTokens();
        if (refreshed) {
          return _request(
            method: method,
            path: path,
            body: body,
            authenticated: authenticated,
            isRetryAfterRefresh: true,
          );
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      final errorObj = decoded['error'] as Map<String, dynamic>?;
      throw ApiException(
        message:
            (errorObj?['message'] as String?) ??
            (decoded['message'] as String?) ??
            'Request failed (${response.statusCode})',
        statusCode: response.statusCode,
        code: errorObj?['code'] as String?,
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        message: 'Unable to reach FinishX servers. Working offline.',
        isNetworkError: true,
      );
    } finally {
      client?.close();
    }
  }

  Future<bool> _tryRefreshTokens() async {
    final currentRefresh = refreshToken;
    if (currentRefresh == null || currentRefresh.isEmpty) return false;
    try {
      final res = await _request(
        method: 'POST',
        path: '/auth/refresh',
        body: {'refreshToken': currentRefresh},
        authenticated: false,
        isRetryAfterRefresh: true,
      );
      final data = res['data'] as Map<String, dynamic>?;
      final nextAccess = data?['accessToken'] as String?;
      final nextRefresh = data?['refreshToken'] as String?;
      if (nextAccess != null && nextRefresh != null) {
        await saveTokens(accessToken: nextAccess, refreshToken: nextRefresh);
        return true;
      }
      return false;
    } catch (_) {
      await clearTokens();
      return false;
    }
  }
}
