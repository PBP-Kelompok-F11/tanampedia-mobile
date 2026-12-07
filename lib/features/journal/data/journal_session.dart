import 'package:http/http.dart' as http;
import 'package:tanampedia/core/network/api_client.dart';
import 'package:tanampedia/core/network/api_exception.dart';

import 'journal_errors.dart';

/// Sends Journal requests with the same token held by the app's auth state.
class JournalTokenSession {
  JournalTokenSession(this.client, {required this.tokenProvider});

  final ApiClient client;
  final String? Function() tokenProvider;

  Future<http.Response> send(http.Request request) {
    if (request.url.origin != client.endpoint('/').origin) {
      throw const ApiException(
        message: 'Alamat server Tanampedia tidak valid.',
      );
    }

    final token = tokenProvider();
    if (token == null || token.isEmpty) {
      throw const JournalAuthException(
        message: 'Sesi login tidak tersedia. Silakan login kembali.',
        statusCode: 401,
      );
    }

    request.headers['Authorization'] = 'Token $token';
    return client.send(request);
  }
}
