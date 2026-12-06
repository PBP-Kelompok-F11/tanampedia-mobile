import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:tanampedia/core/network/api_client.dart';
import 'package:tanampedia/core/network/api_exception.dart';

import 'journal_errors.dart';
import 'journal_session.dart';
import 'models/plant_journal.dart';

export 'package:tanampedia/core/network/api_exception.dart';

export 'journal_errors.dart';
export 'models/plant_journal.dart';

class JournalRepository {
  JournalRepository({ApiClient? client})
    : _session = JournalSession(client ?? ApiClient()),
      _ownsClient = client == null;

  static const _root = '/api/v1/journals/';
  final JournalSession _session;
  final bool _ownsClient;

  String _journal(String id) => '$_root${Uri.encodeComponent(id)}/';
  String _entries(String id) => '${_journal(id)}entries/';
  String _entry(String id, String entryId) =>
      '${_entries(id)}${Uri.encodeComponent(entryId)}/';

  Future<void> signIn(String username, String password) =>
      _session.signIn(username, password, '${_root}me/');

  Future<List<PlantJournal>> list({
    required bool mine,
    String search = '',
    String status = 'all',
    String sort = 'latest',
    bool likedOnly = false,
  }) => _request(
    'GET',
    mine ? '${_root}me/' : _root,
    query: {
      if (search.trim().isNotEmpty) 'search': search.trim(),
      'status': status,
      'sort': sort,
      if (likedOnly) 'liked': '1',
    },
    read: (json) => _readList(json, PlantJournal.fromJson),
  );

  Future<PlantJournal> detail(String id) => _request(
    'GET',
    _journal(id),
    read: (json) => PlantJournal.fromJson(json),
  );

  Future<PlantJournal> create(JournalDraft draft) => _request(
    'POST',
    _root,
    body: draft.toJson(),
    read: (json) => PlantJournal.fromJson(json),
  );

  Future<PlantJournal> update(String id, JournalDraft draft) => _request(
    'PATCH',
    _journal(id),
    body: draft.toJson(),
    read: (json) => PlantJournal.fromJson(json),
  );

  Future<void> delete(String id) =>
      _request('DELETE', _journal(id), read: (_) {});

  Future<List<JournalEntry>> entries(String id) => _request(
    'GET',
    _entries(id),
    read: (json) => _readList(json, JournalEntry.fromJson),
  );

  Future<JournalEntry> createEntry(String id, JournalEntryDraft draft) =>
      _request(
        'POST',
        _entries(id),
        body: draft.toJson(),
        read: (json) => JournalEntry.fromJson(json),
      );

  Future<JournalEntry> updateEntry(
    String id,
    String entryId,
    JournalEntryDraft draft,
  ) => _request(
    'PATCH',
    _entry(id, entryId),
    body: draft.toJson(),
    read: (json) => JournalEntry.fromJson(json),
  );

  Future<void> deleteEntry(String id, String entryId) =>
      _request('DELETE', _entry(id, entryId), read: (_) {});

  Future<JournalLikes> setLiked(String id, bool liked) => _request(
    liked ? 'POST' : 'DELETE',
    '${_journal(id)}like/',
    read: (json) => JournalLikes.fromJson(json),
  );

  static List<T> _readList<T>(
    dynamic json,
    T Function(Map<String, dynamic>) parse,
  ) {
    return (json as List)
        .cast<Map<String, dynamic>>()
        .map(parse)
        .toList(growable: false);
  }

  Future<T> _request<T>(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    required T Function(dynamic) read,
  }) async {
    final uri = _session.client.endpoint(path, queryParameters: query);
    final request = http.Request(method, uri)
      ..followRedirects = false
      ..headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }
    final response = await _session.send(request);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _error(response);
    }
    try {
      return read(
        response.statusCode == 204
            ? null
            : jsonDecode(utf8.decode(response.bodyBytes)),
      );
    } on FormatException {
      throw const ApiException(
        message: 'Format data jurnal dari server tidak valid.',
      );
    } on TypeError {
      throw const ApiException(
        message: 'Format data jurnal dari server tidak valid.',
      );
    }
  }

  ApiException _error(http.Response response) {
    final status = response.statusCode;
    Map<String, dynamic> errors = {};
    try {
      final parsed = jsonDecode(utf8.decode(response.bodyBytes));
      if (parsed is Map<String, dynamic>) errors = parsed;
    } on FormatException {
      // A proxy or Django itself may send HTML. Use the status message below.
    }
    if (status == 400) {
      final fields = <String, String>{};
      for (final field in errors.entries) {
        if (field.value case [final String message, ...]) {
          fields[field.key] = message;
        }
      }
      if (fields.isNotEmpty) return JournalValidationException(fields: fields);
    }
    final detail = errors['detail'];
    if (status == 401 ||
        (status == 403 &&
            detail == 'Authentication credentials were not provided.')) {
      return const JournalAuthException();
    }
    if (status == 403 &&
        detail is String &&
        detail.startsWith('CSRF Failed:')) {
      return const JournalAuthException(
        message: 'Sesi tidak valid. Masuk kembali untuk menyimpan perubahan.',
      );
    }
    final message = switch (status) {
      400 => 'Permintaan jurnal tidak valid. Periksa kembali isian Anda.',
      403 => 'Anda tidak memiliki izin untuk melakukan tindakan ini.',
      404 => 'Jurnal atau catatan ini tidak tersedia.',
      429 => 'Terlalu banyak permintaan. Coba lagi beberapa saat lagi.',
      _ => 'Server jurnal sedang mengalami kendala. Coba lagi.',
    };
    return ApiException(message: message, statusCode: status);
  }

  void close() {
    if (_ownsClient) _session.client.close();
  }
}
