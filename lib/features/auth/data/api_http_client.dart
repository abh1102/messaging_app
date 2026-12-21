import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AuthApiException implements Exception {
  const AuthApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiHttpClient {
  ApiHttpClient({http.Client? client, Uri? baseUri})
    : _client = client ?? http.Client(),
      _baseUri = baseUri ?? Uri.parse('https://api.saanbit.com/v1/api');

  final http.Client _client;
  final Uri _baseUri;
  String? _authToken;

  /// Called whenever a login, signup or logout changes the in-memory token.
  void Function(String? token, {bool persist})? onAuthTokenChanged;

  /// Called when an authenticated request fails with HTTP 401.
  void Function()? onUnauthorized;

  String? get authToken => _authToken;

  void setAuthToken(String? token, {bool persist = true}) {
    final normalized = token?.trim();
    _authToken = (normalized == null || normalized.isEmpty) ? null : normalized;
    onAuthTokenChanged?.call(_authToken, persist: persist);
  }

  /// Restores a token read from persistent storage without rewriting it.
  void restoreAuthToken(String? token) {
    final normalized = token?.trim();
    _authToken = (normalized == null || normalized.isEmpty) ? null : normalized;
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String> query = const {},
  }) async {
    final uri = _baseUri.replace(
      path: '${_baseUri.path}/$path',
      queryParameters: query,
    );
    return _send('GET', path, () => _client.get(uri, headers: _headers));
  }

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) {
    final uri = _baseUri.replace(path: '${_baseUri.path}/$path');
    return _send(
      'POST',
      path,
      () => _client.post(uri, headers: _headers, body: jsonEncode(body)),
    );
  }

  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) {
    final uri = _baseUri.replace(path: '${_baseUri.path}/$path');
    return _send(
      'PUT',
      path,
      () => _client.put(uri, headers: _headers, body: jsonEncode(body)),
    );
  }

  Future<Map<String, dynamic>> patch(String path, Map<String, dynamic> body) {
    final uri = _baseUri.replace(path: '${_baseUri.path}/$path');
    return _send(
      'PATCH',
      path,
      () => _client.patch(uri, headers: _headers, body: jsonEncode(body)),
    );
  }

  Future<Map<String, dynamic>> delete(
    String path, [
    Map<String, dynamic>? body,
  ]) {
    final uri = _baseUri.replace(path: '${_baseUri.path}/$path');
    return _send(
      'DELETE',
      path,
      () => _client.delete(
        uri,
        headers: _headers,
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Map<String, String> get _headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (_authToken case final token?) 'Authorization': 'Bearer $token',
  };

  Future<Map<String, dynamic>> _send(
    String method,
    String path,
    Future<http.Response> Function() request,
  ) async {
    debugPrint('[Saanbit API] $method /$path started');
    try {
      final response = await request();
      debugPrint(
        '[Saanbit API] $method /$path returned HTTP ${response.statusCode}',
      );
      debugPrint(
        '[Saanbit API] $method /$path response: '
        '${_responseSummary(response.body)}',
      );
      return _decode(response);
    } on Object catch (error) {
      debugPrint('[Saanbit API] $method /$path failed: $error');
      rethrow;
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    dynamic decoded;
    try {
      decoded = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body);
    } on FormatException {
      throw const AuthApiException('The server returned an invalid response.');
    }

    if (response.statusCode == 401 && _authToken != null) {
      onUnauthorized?.call();
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthApiException(
        _findString(decoded, const ['message', 'Message', 'error', 'Error']) ??
            'Request failed (${response.statusCode}).',
      );
    }
    if (decoded is Map<String, dynamic>) return decoded;
    return {'data': decoded};
  }

  String _responseSummary(String body) {
    if (body.isEmpty) return '(empty response body)';
    try {
      return jsonEncode(_redact(jsonDecode(body)));
    } on FormatException {
      return '(non-JSON response omitted)';
    }
  }

  dynamic _redact(dynamic value) {
    if (value is Map) {
      return value.map((key, nestedValue) {
        final normalizedKey = key.toString().toLowerCase();
        final isSensitive = const [
          'password',
          'token',
          'secret',
          'phone',
          'email',
          'profilepic',
          'authorization',
        ].any(normalizedKey.contains);
        return MapEntry(key, isSensitive ? '[REDACTED]' : _redact(nestedValue));
      });
    }
    if (value is List) return value.map(_redact).toList();
    return value;
  }

  static dynamic phoneValue(String value) =>
      int.tryParse(value.replaceAll(RegExp(r'\D'), '')) ?? value.trim();

  static String? findString(dynamic value, List<String> keys) =>
      _findString(value, keys);

  static String? _findString(dynamic value, List<String> keys) {
    if (value is Map) {
      for (final key in keys) {
        final candidate = value[key];
        if (candidate is String && candidate.isNotEmpty) return candidate;
      }
      for (final nested in value.values) {
        final found = _findString(nested, keys);
        if (found != null) return found;
      }
    }
    if (value is List) {
      for (final nested in value) {
        final found = _findString(nested, keys);
        if (found != null) return found;
      }
    }
    return null;
  }
}
