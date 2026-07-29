import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'app_config.dart';

/// Error surfaced by [ApiClient]. Carries Laravel's validation payload so
/// forms can show field-level messages.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.errors});

  final String message;
  final int? statusCode;
  final Map<String, List<String>>? errors;

  bool get isUnauthorized => statusCode == 401;
  bool get isValidation => statusCode == 422;
  bool get isNetwork => statusCode == null;

  /// First validation message for [field], if the server reported one.
  String? errorFor(String field) => errors?[field]?.firstOrNull;

  @override
  String toString() => message;
}

extension _FirstOrNull<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

/// Thin wrapper over `package:http` that talks to the Laravel Sanctum
/// REST API exposed under `/api/v1`.
class ApiClient {
  ApiClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final http.Client _http;

  String? _token;

  String? get token => _token;

  set token(String? value) => _token = (value?.isEmpty ?? true) ? null : value;

  String get baseUrl => AppConfig.apiBaseUrl;

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Uri _uri(String endpoint, [Map<String, dynamic>? query]) {
    final normalised = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    final params = query?.entries
        .where((e) => e.value != null && '${e.value}'.isNotEmpty)
        .map((e) => MapEntry(e.key, '${e.value}'));

    final uri = Uri.parse('$baseUrl$normalised');
    if (params == null || params.isEmpty) return uri;
    return uri.replace(queryParameters: {...uri.queryParameters, ...Map.fromEntries(params)});
  }

  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, dynamic>? query,
  }) =>
      _send(() => _http.get(_uri(endpoint, query), headers: _headers));

  Future<Map<String, dynamic>> post(
    String endpoint, [
    Map<String, dynamic>? body,
  ]) =>
      _send(() => _http.post(
            _uri(endpoint),
            headers: _headers,
            body: jsonEncode(body ?? const <String, dynamic>{}),
          ));

  Future<Map<String, dynamic>> put(
    String endpoint, [
    Map<String, dynamic>? body,
  ]) =>
      _send(() => _http.put(
            _uri(endpoint),
            headers: _headers,
            body: jsonEncode(body ?? const <String, dynamic>{}),
          ));

  Future<Map<String, dynamic>> delete(String endpoint) =>
      _send(() => _http.delete(_uri(endpoint), headers: _headers));

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    try {
      final response = await request().timeout(AppConfig.requestTimeout);
      return _decode(response);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(
        'The server took too long to respond. Check that the API is reachable at $baseUrl.',
      );
    } on SocketException {
      throw ApiException(
        'Cannot reach the API server at $baseUrl. Verify the address and that your device is on the same network.',
      );
    } on http.ClientException catch (error) {
      throw ApiException('Network request failed: ${error.message}');
    } on FormatException {
      throw ApiException('The server returned a response that could not be read as JSON.');
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    final body = response.body.trim();
    final dynamic decoded = body.isEmpty ? null : jsonDecode(body);

    // Laravel resource collections return a top-level list only when the
    // controller skips pagination, so normalise both shapes to a map.
    final Map<String, dynamic> payload = switch (decoded) {
      Map<String, dynamic> map => map,
      List<dynamic> list => {'data': list},
      _ => <String, dynamic>{},
    };

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return payload;
    }

    throw ApiException(
      _messageFor(response.statusCode, payload),
      statusCode: response.statusCode,
      errors: _errorsFrom(payload),
    );
  }

  String _messageFor(int statusCode, Map<String, dynamic> payload) {
    final message = payload['message'];
    if (message is String && message.isNotEmpty) return message;

    return switch (statusCode) {
      401 => 'Your session has expired. Please sign in again.',
      403 => 'You do not have permission to perform this action.',
      404 => 'The requested resource was not found.',
      419 => 'Session token mismatch. Please sign in again.',
      422 => 'Some of the submitted values are invalid.',
      >= 500 => 'The server ran into an error. Please try again later.',
      _ => 'Request failed with status $statusCode.',
    };
  }

  Map<String, List<String>>? _errorsFrom(Map<String, dynamic> payload) {
    final raw = payload['errors'];
    if (raw is! Map) return null;
    return raw.map(
      (key, value) => MapEntry(
        '$key',
        value is List ? value.map((v) => '$v').toList() : ['$value'],
      ),
    );
  }

  void close() => _http.close();
}
