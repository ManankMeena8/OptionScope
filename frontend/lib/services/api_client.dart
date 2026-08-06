import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:frontend/config/api_config.dart';
import 'package:frontend/utils/api_exception.dart';
import 'package:http/http.dart' as http;

/// Thin HTTP helper around the OptionScope Express API.
class ApiClient {
  ApiClient({
    http.Client? client,
    String? baseUrl,
    Duration? timeout,
  })  : _client = client ?? http.Client(),
        _baseUrl = (baseUrl ?? ApiConfig.baseUrl).replaceAll(RegExp(r'/$'), ''),
        _timeout = timeout ?? ApiConfig.timeout;

  final http.Client _client;
  final String _baseUrl;
  final Duration _timeout;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? query,
  }) async {
    final uri = Uri.parse('$_baseUrl$path').replace(
      queryParameters: query == null || query.isEmpty ? null : query,
    );

    try {
      final response = await _client.get(uri).timeout(_timeout);
      return _decode(response);
    } on TimeoutException {
      throw const ApiException(
        message: 'Request timed out. Check that the backend is running.',
        code: 'TIMEOUT',
      );
    } on SocketException {
      throw const ApiException(
        message:
            'Unable to reach the backend. Confirm the server is running and the base URL is correct.',
        code: 'NETWORK',
      );
    } on http.ClientException catch (error) {
      throw ApiException(
        message: 'Network error: ${error.message}',
        code: 'NETWORK',
      );
    } on FormatException {
      throw const ApiException(
        message: 'Received an invalid response from the backend.',
        code: 'BAD_RESPONSE',
      );
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    final dynamic decoded =
        response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Unexpected response format from the backend.',
        code: 'BAD_RESPONSE',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = decoded['data'];
      if (data is Map<String, dynamic>) {
        return data;
      }
      // /api/test returns a flat payload without a data wrapper
      return decoded;
    }

    final error = decoded['error'];
    final message = error is Map<String, dynamic>
        ? (error['message'] as String? ?? 'Request failed')
        : 'Request failed (${response.statusCode})';
    final code = error is Map<String, dynamic>
        ? error['code'] as String?
        : 'HTTP_${response.statusCode}';

    throw ApiException(
      message: message,
      statusCode: response.statusCode,
      code: code,
    );
  }

  void close() => _client.close();
}
