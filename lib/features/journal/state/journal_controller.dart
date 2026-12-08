import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/journal_repository.dart';

abstract class _JournalLoadState {
  bool loading = false;
  bool loaded = false;
  String? error;
  bool needsSignIn = false;
  int _version = 0;

  int _begin() {
    loading = true;
    error = null;
    needsSignIn = false;
    return ++_version;
  }

  void _clearData();

  void _reset([String? authMessage]) {
    _version++;
    _clearData();
    loading = false;
    loaded = false;
    error = authMessage;
    needsSignIn = authMessage != null;
  }
}

class JournalFeedState extends _JournalLoadState {
  List<PlantJournal> journals = [];
  bool loadingMore = false;
  bool hasMore = true;
  int nextPage = 1;
  String? moreError;
  String search = '';
  String status = 'all';
  String sort = 'latest';
  bool likedOnly = false;
  bool _visited = false;
  Timer? _debounce;

  @override
  void _clearData() {
    _debounce?.cancel();
    journals = [];
    loadingMore = false;
    hasMore = true;
    nextPage = 1;
    moreError = null;
  }
}

class JournalDetailState extends _JournalLoadState {
  PlantJournal? journal;
  List<JournalEntry> entries = [];

  @override
  void _clearData() {
    journal = null;
    entries = [];
  }
}

class JournalController extends ChangeNotifier {
  JournalController({
    JournalRepository? repository,
    String? Function()? tokenProvider,
  }) : repository =
           repository ?? JournalRepository(tokenProvider: tokenProvider);

  final JournalRepository repository;
  final _feeds = {false: JournalFeedState(), true: JournalFeedState()};
  final _details = <String, JournalDetailState>{};
  final _pendingLikes = <String>{};
  final _pendingDeletes = <String>{};
  int _session = 0;
  bool _disposed = false;

  JournalFeedState feed(bool mine) => _feeds[mine]!;
  JournalDetailState detailState(String id) =>
      _details.putIfAbsent(id, JournalDetailState.new);
  bool likeBusy(String id) => _pendingLikes.contains(id);

  void releaseDetail(String id) => _details.remove(id)?._reset();

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  // Private results and in-flight requests belong to one app auth token.
  void _resetSession([String? authMessage]) {
    _session++;
    for (final state in [..._feeds.values, ..._details.values]) {
      state._reset(authMessage);
    }
    _changed();
  }

  Future<void> ensureFeed(bool mine) async {
    if (!feed(mine)._visited) await refreshFeed(mine);
  }

  Future<void> refreshFeed(bool mine) {
    final state = feed(mine);
    state._debounce?.cancel();
    state._visited = true;
    state.loadingMore = false;
    state.nextPage = 1;
    state.hasMore = true;
    state.moreError = null;
    return _load(state, () async {
      final page = await repository.listPage(
        mine: mine,
        page: 1,
        search: state.search,
        status: state.status,
        sort: state.sort,
        likedOnly: state.likedOnly,
      );
      return () {
        state.journals = page.items.toList();
        state.hasMore = page.hasMore;
        state.nextPage = 2;
      };
    });
  }

  Future<void> loadMoreFeed(bool mine) async {
    final state = feed(mine);
    if (state.loading ||
        state.loadingMore ||
        !state.loaded ||
        !state.hasMore) {
      return;
    }
    final version = state._version;
    final pageNumber = state.nextPage;
    state.loadingMore = true;
    state.moreError = null;
    _changed();
    try {
      final page = await repository.listPage(
        mine: mine,
        page: pageNumber,
        search: state.search,
        status: state.status,
        sort: state.sort,
        likedOnly: state.likedOnly,
      );
      if (_disposed || version != state._version) return;
      state.journals.addAll(page.items);
      state.hasMore = page.hasMore;
      state.nextPage = pageNumber + 1;
    } on ApiException catch (error) {
      if (_disposed || version != state._version) return;
      if (error is JournalAuthException) {
        _resetSession(error.message);
        return;
      }
      state.moreError = error.message;
    } finally {
      if (!_disposed && version == state._version) {
        state.loadingMore = false;
        _changed();
      }
    }
  }

  void setSearch(bool mine, String value) {
    final state = feed(mine);
    final query = value.trim();
    if (state.search == query) return;
    state.search = query;
    state._reset();
    state.loading = true;
    // Invalidate immediately so that a previous result cannot land during the delay.
    state._debounce = Timer(
      const Duration(milliseconds: 320),
      () => refreshFeed(mine),
    );
    _changed();
  }

  Future<void> setFilters(
    bool mine, {
    required String status,
    required String sort,
    required bool likedOnly,
  }) async {
    final state = feed(mine);
    if (state.status == status &&
        state.sort == sort &&
        state.likedOnly == likedOnly) {
      return;
    }
    state.status = status;
    state.sort = sort;
    state.likedOnly = likedOnly;
    state._reset();
    await refreshFeed(mine);
  }

  Future<void> loadDetail(String id) {
    final state = detailState(id);
    return _load(state, () async {
      late PlantJournal journal;
      late List<JournalEntry> entries;
      await Future.wait<void>([
        repository.detail(id).then((result) {
          journal = result;
        }),
        repository.entries(id).then((result) {
          entries = result;
        }),
      ]);
      return () {
        state.journal = journal;
        state.entries = entries;
      };
    });
  }

  Future<void> _load(
    _JournalLoadState state,
    Future<VoidCallback> Function() fetch,
  ) async {
    final version = state._begin();
    _changed();
    try {
      final apply = await fetch();
      if (_disposed || version != state._version) return;
      apply();
      state.loaded = true;
    } on ApiException catch (error) {
      if (_disposed || version != state._version) return;
      if (error is JournalAuthException) {
        _resetSession(error.message);
        return;
      }
      if (error.statusCode == 403 || error.statusCode == 404) {
        state._reset();
      }
      state.error = error.message;
    } finally {
      if (!_disposed && version == state._version) state.loading = false;
      _changed();
    }
  }

  Future<void> _refreshVisited() => Future.wait([
    for (final item in _feeds.entries)
      if (item.value._visited) refreshFeed(item.key),
  ]);

  Future<PlantJournal> journalForEdit(String id) =>
      _inSession(() => repository.detail(id));

  Future<T> _inSession<T>(Future<T> Function() operation) async {
    final session = _session;
    try {
      final result = await operation();
      if (_disposed || session != _session) {
        throw const ApiException(
          message: 'Sesi telah berubah. Muat ulang jurnal.',
        );
      }
      return result;
    } on JournalAuthException catch (error) {
      if (!_disposed && session == _session) _resetSession(error.message);
      rethrow;
    }
  }

  Future<PlantJournal> saveJournal(JournalDraft draft, {String? id}) async {
    final journal = await _inSession(
      () =>
          id == null ? repository.create(draft) : repository.update(id, draft),
    );
    final detail = _details[journal.id];
    if (detail != null) detail.journal = journal;
    // Remove obsolete cards immediately, including private or renamed results.
    for (final state in _feeds.values) {
      state.journals.removeWhere((item) => item.id == journal.id);
    }
    _changed();
    await Future.wait([
      _refreshVisited(),
      if (detail != null && detail.loading) loadDetail(journal.id),
    ]);
    return journal;
  }

  Future<void> deleteJournal(String id) async {
    if (!_pendingDeletes.add(id)) return;
    try {
      await _inSession(() => repository.delete(id));
      releaseDetail(id);
      for (final state in _feeds.values) {
        state.journals.removeWhere((item) => item.id == id);
      }
      _changed();
      await _refreshVisited();
    } finally {
      _pendingDeletes.remove(id);
    }
  }

  Future<void> saveEntry(
    String id,
    JournalEntryDraft draft, {
    String? entryId,
  }) async {
    await _inSession(
      () => entryId == null
          ? repository.createEntry(id, draft)
          : repository.updateEntry(id, entryId, draft),
    );
    if (_details.containsKey(id)) await loadDetail(id);
  }

  Future<void> deleteEntry(String id, String entryId) async {
    if (!_pendingDeletes.add(entryId)) return;
    try {
      await _inSession(() => repository.deleteEntry(id, entryId));
      if (_details.containsKey(id)) await loadDetail(id);
    } finally {
      _pendingDeletes.remove(entryId);
    }
  }

  Future<void> toggleLike(PlantJournal journal) async {
    if (!_pendingLikes.add(journal.id)) return;
    _changed();
    try {
      final likes = await _inSession(
        () => repository.setLiked(journal.id, !journal.isLiked),
      );
      final detail = _details[journal.id];
      if (detail?.journal != null) {
        detail!.journal = detail.journal!.withLikes(likes);
      }
      for (final state in _feeds.values) {
        for (var i = 0; i < state.journals.length; i++) {
          if (state.journals[i].id == journal.id) {
            state.journals[i] = state.journals[i].withLikes(likes);
            break;
          }
        }
        if (state.likedOnly && !likes.liked) {
          state.journals.removeWhere((item) => item.id == journal.id);
        }
      }
      _changed();
      // Let Django resolve sort ties and membership under the active search.
      await Future.wait([
        for (final item in _feeds.entries)
          if (item.value._visited &&
              (item.value.loading ||
                  item.value.likedOnly ||
                  item.value.sort == 'most_liked'))
            refreshFeed(item.key),
        if (detail != null && detail.loading) loadDetail(journal.id),
      ]);
    } finally {
      _pendingLikes.remove(journal.id);
      _changed();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    for (final state in _feeds.values) {
      state._debounce?.cancel();
    }
    repository.close();
    super.dispose();
  }
}
