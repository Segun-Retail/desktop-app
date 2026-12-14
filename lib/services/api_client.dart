import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants/api_config.dart';
import 'session_store.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  final dynamic data;

  ApiException(this.statusCode, this.message, [this.data]);

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Map<String, String> _headers({bool auth = true, Map<String, String>? extra}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final token = SessionStore.instance.accessToken;
    if (auth && token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    if (extra != null) headers.addAll(extra);
    return headers;
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    bool auth = true,
  }) async {
    final res = await _client.get(
      ApiConfig.uri(path, query),
      headers: _headers(auth: auth),
    );
    return _handle(res);
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    bool auth = true,
  }) async {
    final res = await _client.post(
      ApiConfig.uri(path),
      headers: _headers(auth: auth),
      body: body == null ? null : jsonEncode(body),
    );
    return _handle(res);
  }

  Future<dynamic> patch(
    String path, {
    Object? body,
    bool auth = true,
  }) async {
    final res = await _client.patch(
      ApiConfig.uri(path),
      headers: _headers(auth: auth),
      body: body == null ? null : jsonEncode(body),
    );
    return _handle(res);
  }

  Future<dynamic> delete(String path, {bool auth = true}) async {
    final res = await _client.delete(
      ApiConfig.uri(path),
      headers: _headers(auth: auth),
    );
    return _handle(res);
  }

  dynamic _handle(http.Response res) {
    dynamic data;
    if (res.body.isNotEmpty) {
      try {
        data = jsonDecode(res.body);
      } catch (_) {
        data = res.body;
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) return data;

    final message = _extractMessage(data) ?? 'Request failed (${res.statusCode})';
    throw ApiException(res.statusCode, message, data);
  }

  String? _extractMessage(dynamic data) {
    if (data == null) return null;
    if (data is String && data.trim().isNotEmpty) return data;
    if (data is Map) {
      for (final key in const ['detail', 'error', 'message']) {
        final v = data[key];
        if (v is String && v.trim().isNotEmpty) return v;
      }
      // DRF field errors / non_field_errors
      final parts = <String>[];
      data.forEach((k, v) {
        if (v is List && v.isNotEmpty) {
          parts.add('$k: ${v.join(', ')}');
        } else if (v is String && v.trim().isNotEmpty) {
          parts.add('$k: $v');
        }
      });
      if (parts.isNotEmpty) return parts.join('\n');
    }
    return null;
  }
}
