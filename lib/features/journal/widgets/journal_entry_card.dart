import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/features/journal/data/journal_repository.dart';
import 'package:tanampedia/features/journal/widgets/journal_badges.dart';
import 'package:tanampedia/features/journal/widgets/journal_image.dart';

class JournalEntryCard extends StatelessWidget {
  const JournalEntryCard({
    required this.entry,
    required this.onViewPhoto,
    this.onEdit,
    this.onDelete,
    super.key,
  });

  final JournalEntry entry;
  final VoidCallback onViewPhoto;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (condition, foreground, background) = switch (entry.plantCondition) {
      'sehat' => ('Sehat', BaseColors.primary700, BaseColors.primary50),
      'layu' => ('Layu', BaseColors.grey700, BaseColors.grey100),
      'mati' => ('Mati', BaseColors.red700, BaseColors.red50),
      _ => (entry.plantCondition, BaseColors.grey700, BaseColors.grey100),
    };
    return Card.outlined(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: BaseColors.border),
      ),
      color: BaseColors.raised,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    journalDate(entry.createdAt?.toLocal()),
                    style: text.bodySmall?.copyWith(color: BaseColors.grey600),
                  ),
                ),
                if (onEdit != null || onDelete != null)
                  PopupMenuButton<bool>(
                    tooltip: 'Kelola entri ${entry.header}',
                    icon: const Icon(Icons.more_horiz),
                    onSelected: (edit) =>
                        edit ? onEdit?.call() : onDelete?.call(),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: true, child: Text('Edit entri')),
                      PopupMenuItem(value: false, child: Text('Hapus entri')),
                    ],
                  ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(entry.header, style: text.titleLarge),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 3,
                      horizontal: 8,
                    ),
                    child: Text(
                      condition,
                      style: text.labelMedium?.copyWith(color: foreground),
                    ),
                  ),
                ),
              ],
            ),
            Text(entry.content, style: text.bodyMedium),
            if (entry.image.isNotEmpty) ...[
              const SizedBox(height: 12),
              Semantics(
                button: true,
                label: 'Perbesar foto ${entry.header}',
                child: InkWell(
                  onTap: onViewPhoto,
                  child: ExcludeSemantics(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: JournalImage(
                          url: entry.image,
                          label: 'Foto perkembangan ${entry.header}',
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class JournalEntryPhotoPage extends StatelessWidget {
  const JournalEntryPhotoPage({required this.entry, super.key});

  final JournalEntry entry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(entry.header)),
      backgroundColor: BaseColors.grey900,
      body: SafeArea(
        child: InteractiveViewer(
          child: SizedBox.expand(
            child: JournalImage(
              url: entry.image,
              label: 'Foto perkembangan ${entry.header}',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
