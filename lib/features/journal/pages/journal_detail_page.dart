import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/widgets/catalog_states.dart';
import 'package:tanampedia/features/journal/data/journal_repository.dart';
import 'package:tanampedia/features/journal/state/journal_controller.dart';
import 'package:tanampedia/features/journal/state/journal_route_args.dart';
import 'package:tanampedia/features/journal/widgets/journal_badges.dart';
import 'package:tanampedia/features/journal/widgets/journal_dialogs.dart';
import 'package:tanampedia/features/journal/widgets/journal_entry_card.dart';
import 'package:tanampedia/features/journal/widgets/journal_image.dart';

class JournalDetailPage extends StatefulWidget {
  const JournalDetailPage({
    required this.controller,
    required this.journalId,
    super.key,
  });

  final JournalController controller;
  final String journalId;

  @override
  State<JournalDetailPage> createState() => _JournalDetailPageState();
}

class _JournalDetailPageState extends State<JournalDetailPage> {
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reload();
    });
  }

  @override
  void dispose() {
    widget.controller.releaseDetail(widget.journalId);
    super.dispose();
  }

  Future<void> _reload() => widget.controller.loadDetail(widget.journalId);

  void _openEntry([JournalEntry? entry]) {
    final base = '/journal/${Uri.encodeComponent(widget.journalId)}/entries';
    context.push<bool>(
      entry == null
          ? '$base/new'
          : '$base/${Uri.encodeComponent(entry.id)}/edit',
      extra: JournalRouteArgs(controller: widget.controller, entry: entry),
    );
  }

  Future<void> _delete(PlantJournal journal, [JournalEntry? entry]) async {
    if (_deleting) return;
    final confirmed = await (entry == null
        ? confirmJournalDeletion(context, journal.plantName)
        : confirmEntryDeletion(context, entry.header));
    if (!mounted || !confirmed || _deleting) return;
    setState(() => _deleting = true);
    try {
      if (entry == null) {
        await widget.controller.deleteJournal(journal.id);
      } else {
        await widget.controller.deleteEntry(journal.id, entry.id);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(entry == null ? 'Jurnal dihapus.' : 'Entri dihapus.'),
        ),
      );
      if (entry == null) context.pop();
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  Future<void> _like(PlantJournal journal) async {
    try {
      await widget.controller.toggleLike(journal);
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final state = widget.controller.detailState(widget.journalId);
        final journal = state.journal;
        return PopScope(
          canPop: !_deleting,
          child: Scaffold(
            backgroundColor: BaseColors.primary50,
            appBar: AppBar(
              title: const Text('Detail jurnal'),
              automaticallyImplyLeading: !_deleting,
              actions: [
                if (journal != null && journal.isOwner)
                  PopupMenuButton<bool>(
                    tooltip: 'Kelola jurnal',
                    enabled: !_deleting,
                    onSelected: (edit) {
                      if (edit) {
                        context.push<bool>(
                          '/journal/${Uri.encodeComponent(journal.id)}/edit',
                          extra: JournalRouteArgs(
                            controller: widget.controller,
                            journal: journal,
                          ),
                        );
                      } else {
                        _delete(journal);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: true, child: Text('Edit jurnal')),
                      PopupMenuItem(value: false, child: Text('Hapus jurnal')),
                    ],
                  ),
              ],
            ),
            floatingActionButton: journal?.isOwner == true && !_deleting
                ? FloatingActionButton.extended(
                    onPressed: _openEntry,
                    backgroundColor: BaseColors.primary700,
                    foregroundColor: Colors.white,
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah entri'),
                  )
                : null,
            body: SafeArea(top: false, child: _body(state)),
          ),
        );
      },
    );
  }

  Widget _body(JournalDetailState state) {
    final journal = state.journal;
    if (journal == null) {
      if (state.needsSignIn) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              state.error ?? 'Login ke aplikasi untuk membaca jurnal ini.',
              textAlign: TextAlign.center,
            ),
          ),
        );
      }
      if (state.error case final String error) {
        return Center(
          child: SingleChildScrollView(
            child: CatalogErrorState(message: error, onRetry: _reload),
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }
    final entries = state.entries;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: RefreshIndicator(
          onRefresh: _reload,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              journal.isOwner ? 100 : 24,
            ),
            itemCount: 1 + entries.length,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_deleting || state.loading)
                      const LinearProgressIndicator(),
                    if (state.error case final String error)
                      CatalogErrorState(message: error, onRetry: _reload),
                    _JournalOverview(
                      journal: journal,
                      entryCount: journal.entryCount ?? entries.length,
                      onLike:
                          widget.controller.likeBusy(journal.id) || _deleting
                          ? null
                          : () => _like(journal),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Catatan perkembangan',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 12),
                    if (entries.isEmpty)
                      Text(
                        journal.isOwner
                            ? 'Belum ada entri. Tambahkan catatan perkembangan tanamanmu.'
                            : 'Belum ada catatan perkembangan.',
                      ),
                  ],
                );
              }
              final entry = entries[index - 1];
              return JournalEntryCard(
                key: ValueKey(entry.id),
                entry: entry,
                onViewPhoto: () => context.push<void>(
                  '/journal/${Uri.encodeComponent(journal.id)}/entries/${Uri.encodeComponent(entry.id)}/photo',
                  extra: JournalRouteArgs(
                    controller: widget.controller,
                    entry: entry,
                  ),
                ),
                onEdit: journal.isOwner && !_deleting
                    ? () => _openEntry(entry)
                    : null,
                onDelete: journal.isOwner && !_deleting
                    ? () => _delete(journal, entry)
                    : null,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _JournalOverview extends StatelessWidget {
  const _JournalOverview({
    required this.journal,
    required this.entryCount,
    required this.onLike,
  });

  final PlantJournal journal;
  final int entryCount;
  final VoidCallback? onLike;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: AspectRatio(
            aspectRatio: 2,
            child: Stack(
              fit: StackFit.expand,
              children: [
                JournalImage(
                  url: journal.thumbnail,
                  label: 'Foto sampul ${journal.plantName}',
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Row(
                    children: [
                      JournalVisibilityBadge(isPublic: journal.isPublic),
                      const SizedBox(width: 8),
                      JournalStatusBadge(status: journal.status),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          journal.plantName,
          style: text.headlineLarge?.copyWith(color: BaseColors.primary900),
        ),
        const SizedBox(height: 4),
        if (journal.description.isNotEmpty) ...[
          Text(journal.description, style: text.bodyLarge),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            const Icon(
              Icons.person_outline,
              size: 25,
              color: BaseColors.primary700,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                journal.isOwner ? 'Jurnal saya' : 'Pengguna #${journal.userId}',
                style: text.bodyMedium,
              ),
            ),
            JournalLikeButton(
              liked: journal.isLiked,
              count: journal.likesCount,
              onPressed: onLike,
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: _SummaryField(
                  label: 'Tanggal mulai',
                  value: journalDate(journal.startDate),
                ),
              ),
              Expanded(
                child: _SummaryField(
                  label: 'Jumlah entri',
                  value: '$entryCount entri',
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        const SizedBox(height: 16),
        Text(
          'Detail tanaman',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: BaseColors.raised,
            borderRadius: BorderRadius.circular(18),
            border: BoxBorder.all(color: BaseColors.border)
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: _PlantDetailField(
                      label: 'Tanaman',
                      value: journal.plantName,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _PlantDetailField(
                      label: 'Media tanam',
                      value: journal.growingMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _PlantDetailField(
                      label: 'Lokasi',
                      value: journal.location,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _PlantDetailField(
                      label: 'Status',
                      value: journalStatusLabel(journal.status),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryField extends StatelessWidget {
  const _SummaryField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: BaseColors.grey700),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            style: text.titleMedium?.copyWith(color: BaseColors.primary900),
          ),
        ],
      ),
    );
  }
}

class _PlantDetailField extends StatelessWidget {
  const _PlantDetailField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: text.bodyMedium?.copyWith(color: BaseColors.grey700),
        ),
        const SizedBox(height: 4),
        Text(
          value.isEmpty ? 'Belum diisi' : value,
          style: text.titleMedium?.copyWith(color: BaseColors.primary900),
        ),
      ],
    );
  }
}
