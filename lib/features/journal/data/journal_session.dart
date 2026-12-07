import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:tanampedia/core/network/api_client.dart';
import 'package:tanampedia/core/network/api_exception.dart';

import 'journal_errors.dart';

/// Uses the same username/password form and rotated CSRF cookie as Django.
/// Native cookies live only in this session. Browsers manage same-origin cookies.
class JournalSession {
  JournalSession(this.client);

  final ApiClient client;
  String _sessionId = '';
  String _csrf = '';

  static final _djangoCookies = RegExp(
    r'(?:^|,\s*)(sessionid|csrftoken)=([^;,\s]*)',
  );
  static final _formToken = RegExp(
    r'name="csrfmiddlewaretoken"\s+value="([a-zA-Z0-9]+)"',
  );

  Future<void> signIn(String username, String password, String nextPath) async {
    _sessionId = '';
    _csrf = '';
    await _readLoginForm();
    final request = http.Request('POST', client.endpoint('/login/'))
      ..followRedirects = kIsWeb
      ..headers['Accept'] = 'application/json'
      ..bodyFields = {
        'username': username,
        'password': password,
        'csrfmiddlewaretoken': _csrf,
        'next': nextPath,
      };
    final response = await send(request);
    if (kIsWeb) {
      // Django redirects a successful form submission to the requested JSON
      // list. Invalid credentials re-render the HTML login form with HTTP 200.
      if (response.statusCode == 200 &&
          (response.headers['content-type'] ?? '').startsWith(
            'application/json',
          )) {
        _csrf = '';
        await _readLoginForm();
        return;
      }
    } else if (response.statusCode == 302 && _sessionId.isNotEmpty) {
      return;
    }
    if (response.statusCode >= 500) {
      throw const ApiException(
        message: 'Server sedang mengalami kendala. Coba lagi.',
      );
    }
    throw const JournalAuthException(
      message:
          'Gagal masuk. Periksa nama pengguna dan kata sandi, lalu coba lagi.',
    );
  }

  Future<void> _readLoginForm() async {
    final request = http.Request('GET', client.endpoint('/login/'))
      ..followRedirects = false;
    final response = await send(request);
    if (kIsWeb) {
      _csrf = _formToken.firstMatch(response.body)?.group(1) ?? '';
    }
    if (response.statusCode != 200 || _csrf.isEmpty) {
      throw const ApiException(
        message:
            'Formulir masuk tidak tersedia. Periksa koneksi ke Tanampedia.',
      );
    }
  }

  Future<http.Response> send(http.Request request) async {
    if (request.url.origin != client.endpoint('/').origin) {
      throw const ApiException(
        message: 'Alamat server Tanampedia tidak valid.',
      );
    }
    if (kIsWeb) {
      // An existing browser login can outlive this Flutter page.
      if (request.method != 'GET' && _csrf.isEmpty) await _readLoginForm();
    } else {
      final cookies = [
        if (_csrf.isNotEmpty) 'csrftoken=$_csrf',
        if (_sessionId.isNotEmpty) 'sessionid=$_sessionId',
      ];
      if (cookies.isNotEmpty) request.headers['Cookie'] = cookies.join('; ');
      if (request.method != 'GET') {
        request.headers['Origin'] = request.url.origin;
      }
    }
    if (request.method != 'GET' && _csrf.isNotEmpty) {
      request.headers['X-CSRFToken'] = _csrf;
    }
    final response = await client.send(request);
    if (!kIsWeb) {
      // package:http combines repeated Set-Cookie headers. An Expires
      // attribute can contain a comma, so match only Django's cookie names.
      final header = response.headers['set-cookie'] ?? '';
      for (final match in _djangoCookies.allMatches(header)) {
        if (match[1] == 'sessionid') {
          _sessionId = match[2]!;
        } else {
          _csrf = match[2]!;
        }
      }
    }
    return response;
  }
}
