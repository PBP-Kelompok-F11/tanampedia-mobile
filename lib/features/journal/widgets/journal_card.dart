import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/features/journal/data/journal_repository.dart';
import 'package:tanampedia/features/journal/widgets/journal_badges.dart';
import 'package:tanampedia/features/journal/widgets/journal_image.dart';

enum JournalAction { addEntry, edit, delete }

class JournalCard extends StatelessWidget {
  const JournalCard({
    super.key,
    required this.journal,
    required this.onOpen,
    required this.onLike,
    this.onManage,
    this.busy = false,
  });

  final PlantJournal journal;
  final VoidCallback onOpen;
  final VoidCallback? onLike;
  final ValueChanged<JournalAction>? onManage;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final title = Text(
      journal.plantName,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: text.headlineMedium?.copyWith(color: BaseColors.primary900),
    );
    final photo = JournalImage(
      url: journal.thumbnail,
      label: 'Foto ${journal.plantName}',
    );
    final status = JournalStatusBadge(status: journal.status);
    final like = JournalLikeButton(
      liked: journal.isLiked,
      count: journal.likesCount,
      onPressed: onLike,
    );
    final date = _Metadata(
      icon: Icons.calendar_today_outlined,
      text: journal.startDate == null
          ? 'Tanggal mulai tidak tersedia'
          : 'Mulai ${journalDate(journal.startDate)}',
    );

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: BaseColors.raised,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: BaseColors.border),
      ),
      child: InkWell(
        onTap: busy ? null : onOpen,
        child: onManage == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    children: [
                      AspectRatio(aspectRatio: 2.35, child: photo),
                      Positioned(top: 12, right: 12, child: status),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                    child: title,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                    child: _Metadata(
                      icon: Icons.person_outline_rounded,
                      text: 'Pengguna #${journal.userId}',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 8, 4),
                    child: Row(
                      children: [
                        Expanded(child: date),
                        like,
                      ],
                    ),
                  ),
                ],
              )
            : Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 8, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox.square(dimension: 68, child: photo),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              title,
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  status,
                                  _Metadata(
                                    icon: journal.isPublic
                                        ? Icons.public_rounded
                                        : Icons.lock_outline_rounded,
                                    text: journal.isPublic
                                        ? 'Publik'
                                        : 'Pribadi',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (busy)
                          const SizedBox.square(
                            dimension: 48,
                            child: Center(
                              child: SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          )
                        else
                          PopupMenuButton<JournalAction>(
                            tooltip: 'Kelola ${journal.plantName}',
                            icon: const Icon(Icons.more_vert_rounded),
                            onSelected: onManage,
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: JournalAction.addEntry,
                                child: Text('Tambah entri'),
                              ),
                              PopupMenuItem(
                                value: JournalAction.edit,
                                child: Text('Edit jurnal'),
                              ),
                              PopupMenuItem(
                                value: JournalAction.delete,
                                child: Text('Hapus jurnal'),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(child: date),
                        like,
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _Metadata extends StatelessWidget {
  const _Metadata({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: BaseColors.grey600),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: BaseColors.grey600),
          ),
        ),
      ],
    );
  }
}
