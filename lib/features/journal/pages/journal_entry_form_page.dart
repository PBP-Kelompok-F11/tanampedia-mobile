import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/features/journal/data/journal_repository.dart';
import 'package:tanampedia/features/journal/state/journal_controller.dart';
import 'package:tanampedia/features/journal/widgets/journal_editor.dart';

class JournalEntryFormPage extends StatefulWidget {
  const JournalEntryFormPage({
    required this.controller,
    required this.journalId,
    this.entry,
    super.key,
  });

  final JournalController controller;
  final String journalId;
  final JournalEntry? entry;

  @override
  State<JournalEntryFormPage> createState() => _JournalEntryFormPageState();
}

class _JournalEntryFormPageState extends State<JournalEntryFormPage> {
  late String _header, _content, _image, _condition;

  Future<void> _save() => widget.controller.saveEntry(
    widget.journalId,
    JournalEntryDraft(
      header: _header,
      content: _content,
      plantCondition: _condition,
      image: _image,
    ),
    entryId: widget.entry?.id,
  );

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    return JournalEditor(
      title: entry == null ? 'Tambah entri' : 'Edit entri',
      submitLabel: 'Simpan entri',
      successMessage: 'Entri perkembangan disimpan.',
      onSave: _save,
      fields: (errors) => [
        JournalTextField(
          label: 'Judul entri',
          requiredField: true,
          initial: entry?.header ?? '',
          serverError: errors['header'],
          onSaved: (value) => _header = value,
        ),
        JournalTextField(
          label: 'Catatan perkembangan',
          requiredField: true,
          multiline: true,
          initial: entry?.content ?? '',
          serverError: errors['content'],
          onSaved: (value) => _content = value,
        ),
        JournalChoiceField(
          label: 'Kondisi tanaman',
          choices: const {'sehat': 'Sehat', 'layu': 'Layu', 'mati': 'Mati'},
          initial: entry?.plantCondition,
          serverError: errors['plant_condition'],
          onSaved: (value) => _condition = value,
        ),
        JournalTextField(
          label: 'URL foto perkembangan',
          url: true,
          initial: entry?.image ?? '',
          serverError: errors['image'],
          onSaved: (value) => _image = value,
        ),
      ],
    );
  }
}
