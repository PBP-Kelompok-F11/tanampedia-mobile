import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/widgets/catalog_states.dart';
import 'package:tanampedia/features/journal/data/journal_repository.dart';
import 'package:tanampedia/features/journal/state/journal_controller.dart';
import 'package:tanampedia/features/journal/state/journal_route_args.dart';
import 'package:tanampedia/features/journal/widgets/journal_badges.dart';
import 'package:tanampedia/features/journal/widgets/journal_card.dart';
import 'package:tanampedia/features/journal/widgets/journal_dialogs.dart';
import 'package:tanampedia/features/journal/widgets/journal_filter_sheet.dart';

class JournalFeedTab extends StatefulWidget {
  const JournalFeedTab({
    super.key,
    required this.controller,
    required this.mine,
    required this.onCreate,
  });

  final JournalController controller;
  final bool mine;
  final VoidCallback onCreate;

  @override
  State<JournalFeedTab> createState() => _JournalFeedTabState();
}

class _JournalFeedTabState extends State<JournalFeedTab>
    with AutomaticKeepAliveClientMixin {
  late final _search = TextEditingController(text: _feed.search);
  late final _scrollController = ScrollController()..addListener(_onScroll);
  final _working = <String>{};
  JournalController get _controller => widget.controller;
  JournalFeedState get _feed => _controller.feed(widget.mine);

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.extentAfter < 480) {
      _controller.loadMoreFeed(widget.mine);
    }
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _search.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    _controller.setSearch(widget.mine, '');
  }

  void _reset() {
    _clearSearch();
    _controller.setFilters(
      widget.mine,
      status: 'all',
      sort: 'latest',
      likedOnly: false,
    );
  }

  Future<void> _filters() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final selected = await context.push<JournalFilters>(
      '/journal/filters',
      extra: (
        status: _feed.status,
        sort: _feed.sort,
        likedOnly: _feed.likedOnly,
      ),
    );
    if (!mounted || selected == null) return;
    _controller.setFilters(
      widget.mine,
      status: selected.status,
      sort: selected.sort,
      likedOnly: selected.likedOnly,
    );
  }

  Future<void> _like(PlantJournal journal) async {
    try {
      await _controller.toggleLike(journal);
    } on ApiException catch (error) {
      if (mounted) _showError(error);
    }
  }

  void _showError(ApiException error) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(error.message)));
  }

  void _open(PlantJournal journal) {
    FocusManager.instance.primaryFocus?.unfocus();
    context.push<void>(
      '/journal/${Uri.encodeComponent(journal.id)}',
      extra: JournalRouteArgs(controller: _controller),
    );
  }

  Future<void> _manage(PlantJournal journal, JournalAction action) async {
    if (_working.contains(journal.id)) return;
    if (action == JournalAction.delete) {
      final confirmed = await confirmJournalDeletion(
        context,
        journal.plantName,
      );
      if (!mounted || !confirmed || _working.contains(journal.id)) return;
    }
    setState(() => _working.add(journal.id));
    try {
      switch (action) {
        case JournalAction.addEntry:
          if (mounted) setState(() => _working.remove(journal.id));
          await context.push<bool>(
            '/journal/${Uri.encodeComponent(journal.id)}/entries/new',
            extra: JournalRouteArgs(controller: _controller),
          );
        case JournalAction.edit:
          final details = await _controller.journalForEdit(journal.id);
          if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
          if (!details.isOwner) {
            await _controller.refreshFeed(true);
            throw const ApiException(
              message: 'Hanya pemilik yang dapat mengedit jurnal ini.',
            );
          }
          if (mounted) setState(() => _working.remove(journal.id));
          await context.push<bool>(
            '/journal/${Uri.encodeComponent(journal.id)}/edit',
            extra: JournalRouteArgs(controller: _controller, journal: details),
          );
        case JournalAction.delete:
          await _controller.deleteJournal(journal.id);
          if (mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Jurnal dihapus.')));
          }
      }
    } on ApiException catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) setState(() => _working.remove(journal.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => LayoutBuilder(
        builder: (context, constraints) {
          final inset = ((constraints.maxWidth - 680) / 2).clamp(
            16.0,
            double.infinity,
          );
          return RefreshIndicator(
            onRefresh: () => _controller.refreshFeed(widget.mine),
            child: CustomScrollView(
              controller: _scrollController,
              key: PageStorageKey(
                widget.mine ? 'personal-journals' : 'public-journals',
              ),
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                if (!_feed.needsSignIn)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(inset, 12, inset, 10),
                    sliver: SliverToBoxAdapter(child: _searchAndFilters()),
                  ),
                if (_feed.loading && _feed.journals.isNotEmpty)
                  const SliverToBoxAdapter(
                    child: LinearProgressIndicator(minHeight: 2),
                  ),
                if (_feed.needsSignIn ||
                    _feed.error != null ||
                    _feed.journals.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _stateContent(),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      inset,
                      0,
                      inset,
                      (widget.mine ? 88 : 24) +
                          MediaQuery.paddingOf(context).bottom,
                    ),
                    sliver: SliverList.builder(
                      itemCount:
                          _feed.journals.length +
                          (_feed.loadingMore || _feed.moreError != null ? 1 : 0),
                      itemBuilder: (_, index) {
                        if (index >= _feed.journals.length) {
                          final moreError = _feed.moreError;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: moreError != null
                                ? Center(
                                    child: TextButton.icon(
                                      onPressed: () =>
                                          _controller.loadMoreFeed(widget.mine),
                                      icon: const Icon(Icons.refresh_rounded),
                                      label: Text(
                                        'Gagal memuat. Coba lagi: $moreError',
                                      ),
                                    ),
                                  )
                                : const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                          );
                        }
                        final journal = _feed.journals[index];
                        return Padding(
                          key: ValueKey(journal.id),
                          padding: const EdgeInsets.only(bottom: 12),
                          child: JournalCard(
                            journal: journal,
                            busy: _working.contains(journal.id),
                            onOpen: () => _open(journal),
                            onLike: _controller.likeBusy(journal.id)
                                ? null
                                : () => _like(journal),
                            onManage: widget.mine
                                ? (action) => _manage(journal, action)
                                : null,
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _searchAndFilters() {
    final active = [
      if (_feed.sort == 'most_liked') 'Paling disukai',
      if (_feed.status != 'all') journalStatusLabel(_feed.status),
      if (_feed.likedOnly) 'Saya sukai',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _search,
                onChanged: (value) => _controller.setSearch(widget.mine, value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  labelText: 'Cari jurnal',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: ValueListenableBuilder(
                    valueListenable: _search,
                    builder: (_, value, _) => value.text.isEmpty
                        ? const SizedBox.shrink()
                        : IconButton(
                            tooltip: 'Hapus pencarian',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: _clearSearch,
                          ),
                  ),
                  filled: true,
                  fillColor: BaseColors.raised,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: BaseColors.grey300),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: 'Filter dan urutan',
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
              onPressed: _filters,
              icon: Badge(
                isLabelVisible: active.isNotEmpty,
                child: const Icon(Icons.tune_rounded),
              ),
            ),
          ],
        ),
        if (active.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    active.join(' · '),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                TextButton(
                  onPressed: () => _controller.setFilters(
                    widget.mine,
                    status: 'all',
                    sort: 'latest',
                    likedOnly: false,
                  ),
                  child: const Text('Reset filter'),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _stateContent() {
    if (_feed.needsSignIn) {
      return _FeedMessage(
        icon: Icons.lock_outline_rounded,
        title: 'Sesi login diperlukan',
        description: 'Login ke aplikasi untuk membaca dan mengelola jurnal.',
      );
    }
    if (_feed.error case final message?) {
      return CatalogErrorState(
        message: message,
        onRetry: () => _controller.refreshFeed(widget.mine),
      );
    }
    if (_feed.loading || !_feed.loaded) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_feed.search.trim().isNotEmpty ||
        _feed.likedOnly ||
        _feed.status != 'all') {
      return _FeedMessage(
        icon: Icons.search_off_rounded,
        title: 'Jurnal tidak ditemukan',
        description: 'Coba kata kunci lain atau hapus filter yang dipilih.',
        action: 'Tampilkan semua jurnal',
        onAction: _reset,
      );
    }
    return widget.mine
        ? _FeedMessage(
            icon: Icons.auto_stories_outlined,
            title: 'Mulai jurnal pertamamu',
            description: 'Catat perjalanan tanamanmu sejak hari pertama.',
            action: 'Buat jurnal',
            onAction: widget.onCreate,
          )
        : const _FeedMessage(
            icon: Icons.yard_outlined,
            title: 'Belum ada jurnal publik',
            description: 'Jurnal yang dibagikan komunitas akan muncul di sini.',
          );
  }
}

class _FeedMessage extends StatelessWidget {
  const _FeedMessage({
    required this.icon,
    required this.title,
    required this.description,
    this.action,
    this.onAction,
  });
  final IconData icon;
  final String title;
  final String description;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 40, color: BaseColors.primary600),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(description, textAlign: TextAlign.center),
              if (action != null) ...[
                const SizedBox(height: 16),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: BaseColors.primary700,
                  ),
                  onPressed: onAction,
                  child: Text(action!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
