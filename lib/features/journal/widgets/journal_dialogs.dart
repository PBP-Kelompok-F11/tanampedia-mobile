import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';

Future<bool> confirmJournalDeletion(BuildContext context, String plantName) {
  return _confirmDeletion(
    context,
    'Hapus jurnal?',
    'Jurnal “$plantName” beserta seluruh entri dan tanda suka akan dihapus permanen.',
  );
}

Future<bool> confirmEntryDeletion(BuildContext context, String header) {
  return _confirmDeletion(
    context,
    'Hapus entri?',
    'Entri “$header” akan dihapus permanen dari jurnal ini.',
  );
}

Future<bool> _confirmDeletion(
  BuildContext context,
  String title,
  String message,
) async {
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          scrollable: true,
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: BaseColors.red700),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        ),
      ) ??
      false;
}
