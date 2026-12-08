import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/widgets/catalog_states.dart';
import 'package:tanampedia/features/journal/data/journal_repository.dart';
import 'package:tanampedia/features/journal/pages/journal_entry_form_page.dart';
import 'package:tanampedia/features/journal/pages/journal_form_page.dart';
import 'package:tanampedia/features/journal/state/journal_controller.dart';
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

  void _openForm(Widget page) {
    Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => page));
  }

  void _openEntry([JournalEntry? entry]) {
    _openForm(
      JournalEntryFormPage(
        controller: widget.controller,
        journalId: widget.journalId,
        entry: entry,
      ),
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
      if (entry == null) Navigator.of(context).pop();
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
                        _openForm(
                          JournalFormPage(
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
                      onLike:
                          widget.controller.likeBusy(journal.id) || _deleting
                          ? null
                          : () => _like(journal),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Catatan perkembangan (${journal.entryCount ?? entries.length})',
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
  const _JournalOverview({required this.journal, required this.onLike});

  final PlantJournal journal;
  final VoidCallback? onLike;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      JournalVisibilityBadge(isPublic: journal.isPublic),
                      const SizedBox(height: 8),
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
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(
              Icons.person_outline,
              size: 20,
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
        if (journal.description.isNotEmpty) ...[
          Text(journal.description, style: text.bodyLarge),
          const SizedBox(height: 12),
        ],
        const Divider(height: 1),
        const SizedBox(height: 12),
        _MetaLine(
          icon: Icons.calendar_today_outlined,
          label: 'Tanggal mulai',
          value: journalDate(journal.startDate),
        ),
        if (journal.growingMedium.isNotEmpty)
          _MetaLine(
            icon: Icons.grass_outlined,
            label: 'Media tanam',
            value: journal.growingMedium,
          ),
        if (journal.location.isNotEmpty)
          _MetaLine(
            icon: Icons.place_outlined,
            label: 'Lokasi',
            value: journal.location,
          ),
      ],
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: BaseColors.primary700),
          const SizedBox(width: 8),
          Expanded(child: Text('$label · $value')),
        ],
      ),
    );
  }
}
