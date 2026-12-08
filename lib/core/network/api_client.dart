import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:tanampedia/core/constants/api_constants.dart';
import 'package:tanampedia/core/network/api_exception.dart';

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Uri endpoint(String path, {Map<String, String>? queryParameters}) {
    return Uri.parse('${ApiConstants.baseUrl}$path')
        .replace(queryParameters: queryParameters);
  }

  Future<http.Response> send(http.Request request) async {
    try {
      return await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 8));
    } on Exception {
      throw const ApiException(
        message: 'Tidak dapat terhubung ke server. Periksa koneksi internet.',
      );
    }
  }

  void close() => _client.close();

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? queryParameters,
    String? token,
  }) async {
    final uri = endpoint(path, queryParameters: queryParameters);

    return _send(() => _client.get(uri, headers: _headers(token)));
  }

  Future<List<dynamic>> getJsonList(
    String path, {
    Map<String, String>? queryParameters,
    String? token,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$path')
        .replace(queryParameters: queryParameters);

    return _sendList(() => _client.get(uri, headers: _headers(token)));
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$path');

    return _send(
      () => _client.post(
        uri,
        headers: _headers(token),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<Map<String, dynamic>> patchJson(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$path');

    return _send(
      () => _client.patch(
        uri,
        headers: _headers(token),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    final decoded = await _sendDecoded(request);
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException(message: 'Format data dari server tidak valid.');
    }
    return decoded;
  }

  Future<List<dynamic>> _sendList(
    Future<http.Response> Function() request,
  ) async {
    final decoded = await _sendDecoded(request);
    if (decoded is! List<dynamic>) {
      throw const ApiException(message: 'Format data dari server tidak valid.');
    }
    return decoded;
  }

  Future<dynamic> _sendDecoded(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(const Duration(seconds: 8));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw _mapErrorResponse(response);
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const ApiException(
          message: 'Format data dari server tidak valid.',
        );
      }

      return decoded;
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException(message: 'Format data dari server tidak valid.');
    } on Exception {
      throw const ApiException(
        message: 'Tidak dapat terhubung ke server. Periksa koneksi internet.',
      );
    }
  }

  Map<String, String> _headers(String? token) {
    return <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Token $token',
    };
  }

  ApiException _mapErrorResponse(http.Response response) {
    final decoded = _tryDecode(response.body);

    if (decoded is Map<String, dynamic>) {
      final message = decoded['message'];
      final detail = decoded['detail'];
      final error = decoded['error'];
      if (message is String) {
        return ApiException(
          message: message,
          statusCode: response.statusCode,
          fieldErrors: _parseFieldErrors(decoded['errors']),
        );
      }
      if (detail is String) {
        return ApiException(message: detail, statusCode: response.statusCode);
      }
      if (error is String) {
        return ApiException(message: error, statusCode: response.statusCode);
      }

      // Some endpoints (e.g. profile edit validation) return a bare
      // {"field": ["error", ...]} dict with no status/message/detail wrapper.
      final bareFieldErrors = _parseFieldErrors(decoded);
      if (bareFieldErrors != null) {
        return ApiException(
          message: 'Periksa kembali input kamu.',
          statusCode: response.statusCode,
          fieldErrors: bareFieldErrors,
        );
      }
    }

    return _mapHttpError(response.statusCode);
  }

  Map<String, List<String>>? _parseFieldErrors(dynamic errors) {
    if (errors is! Map) {
      return null;
    }
    final result = <String, List<String>>{};
    for (final entry in errors.entries) {
      final field = entry.key.toString();
      final rawMessages = entry.value;
      if (rawMessages is! List) {
        continue;
      }
      result[field] = rawMessages.map((item) {
        if (item is Map && item['message'] is String) {
          return item['message'] as String;
        }
        return item.toString();
      }).toList();
    }
    return result.isEmpty ? null : result;
  }

  dynamic _tryDecode(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      return null;
    }
  }

  ApiException _mapHttpError(int statusCode) {
    if (statusCode == 401 || statusCode == 403) {
      return ApiException(
        message: 'Akses ditolak oleh server.',
        statusCode: statusCode,
      );
    }
    if (statusCode == 404) {
      return ApiException(
        message: 'Data tidak ditemukan.',
        statusCode: statusCode,
      );
    }
    if (statusCode == 429) {
      return ApiException(
        message: 'Batas permintaan tercapai. Coba lagi beberapa saat lagi.',
        statusCode: statusCode,
      );
    }
    return ApiException(
      message: 'Server sedang mengalami kendala.',
      statusCode: statusCode,
    );
  }
}
