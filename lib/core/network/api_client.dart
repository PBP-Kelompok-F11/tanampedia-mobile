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
  }) async {
    final uri = endpoint(path, queryParameters: queryParameters);

    try {
      final response = await send(
        http.Request('GET', uri)..headers.addAll(_headers),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw _mapHttpError(response.statusCode);
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const ApiException(message: 'Format data dari server tidak valid.');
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

  Map<String, String> get _headers {
    return <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
  }

  ApiException _mapHttpError(int statusCode) {
    if (statusCode == 401 || statusCode == 403) {
      return ApiException(
        message: 'Akses ke katalog ditolak oleh server.',
        statusCode: statusCode,
      );
    }
    if (statusCode == 404) {
      return ApiException(
        message: 'Data katalog tidak ditemukan.',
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
      message: 'Server katalog sedang mengalami kendala.',
      statusCode: statusCode,
    );
  }
}
