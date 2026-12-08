import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/features/journal/widgets/journal_badges.dart';

typedef JournalFilters = ({String status, String sort, bool likedOnly});

class JournalFilterSheet extends StatefulWidget {
  const JournalFilterSheet({super.key, required this.initial});

  final JournalFilters initial;

  @override
  State<JournalFilterSheet> createState() => _JournalFilterSheetState();
}

class _JournalFilterSheetState extends State<JournalFilterSheet> {
  late String _status = widget.initial.status;
  late String _sort = widget.initial.sort;
  late bool _likedOnly = widget.initial.likedOnly;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Filter dan urutan', style: text.headlineMedium),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _sort = 'latest';
                    _status = 'all';
                    _likedOnly = false;
                  }),
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Urutkan', style: text.titleMedium),
            Wrap(
              spacing: 8,
              children: [
                for (final (value, label) in const [
                  ('latest', 'Terbaru'),
                  ('most_liked', 'Paling disukai'),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: _sort == value,
                    onSelected: (_) => setState(() => _sort = value),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Status budidaya', style: text.titleMedium),
            Wrap(
              spacing: 8,
              children: [
                for (final value in const ['all', 'aktif', 'panen', 'gagal'])
                  ChoiceChip(
                    label: Text(journalStatusLabel(value)),
                    selected: _status == value,
                    onSelected: (_) => setState(() => _status = value),
                  ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Hanya yang saya sukai'),
              value: _likedOnly,
              onChanged: (value) => setState(() => _likedOnly = value),
            ),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: BaseColors.primary700,
                minimumSize: const Size(0, 48),
              ),
              onPressed: () => context.pop<JournalFilters>((
                status: _status,
                sort: _sort,
                likedOnly: _likedOnly,
              )),
              child: const Text('Terapkan'),
            ),
          ],
        ),
      ),
    );
  }
}
