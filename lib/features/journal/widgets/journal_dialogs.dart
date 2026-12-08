import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/features/journal/state/journal_route_args.dart';

Future<bool> confirmJournalDeletion(BuildContext context, String plantName) {
  return _confirmDeletion(
    context,
    'Hapus jurnal?',
    'Jurnal "$plantName" beserta seluruh entri dan tanda suka akan dihapus permanen.',
  );
}

Future<bool> confirmEntryDeletion(BuildContext context, String header) {
  return _confirmDeletion(
    context,
    'Hapus entri?',
    'Entri "$header" akan dihapus permanen dari jurnal ini.',
  );
}

Future<bool> _confirmDeletion(
  BuildContext context,
  String title,
  String message,
) async {
  final confirmed = await context.push<bool>(
    '/journal/confirm-delete',
    extra: JournalDeleteRouteArgs(title: title, message: message),
  );
  return confirmed ?? false;
}

class JournalDeleteConfirmDialog extends StatelessWidget {
  const JournalDeleteConfirmDialog({required this.args, super.key});

  final JournalDeleteRouteArgs args;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(args.title),
      content: Text(args.message),
      actions: [
        TextButton(
          onPressed: () => context.pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: BaseColors.red700),
          onPressed: () => context.pop(true),
          child: const Text('Hapus'),
        ),
      ],
    );
  }
}
