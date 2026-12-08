import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/features/journal/data/journal_repository.dart';
import 'package:tanampedia/features/journal/state/journal_controller.dart';
import 'package:tanampedia/features/journal/widgets/journal_editor.dart';

class JournalFormPage extends StatefulWidget {
  const JournalFormPage({required this.controller, this.journal, super.key});

  final JournalController controller;
  final PlantJournal? journal;

  @override
  State<JournalFormPage> createState() => _JournalFormPageState();
}

class _JournalFormPageState extends State<JournalFormPage> {
  late String _plantName, _description, _thumbnail, _medium, _location, _status;
  late bool _public;

  Future<void> _save() async {
    await widget.controller.saveJournal(
      JournalDraft(
        plantName: _plantName,
        description: _description,
        thumbnail: _thumbnail,
        growingMedium: _medium,
        location: _location,
        status: _status,
        isPublic: _public,
      ),
      id: widget.journal?.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final journal = widget.journal;
    return JournalEditor(
      title: journal == null ? 'Buat jurnal' : 'Edit jurnal',
      submitLabel: journal == null ? 'Buat jurnal' : 'Simpan perubahan',
      successMessage: journal == null
          ? 'Jurnal berhasil dibuat.'
          : 'Perubahan jurnal disimpan.',
      onSave: _save,
      fields: (errors) => [
        JournalTextField(
          label: 'Nama tanaman',
          requiredField: true,
          initial: journal?.plantName ?? '',
          serverError: errors['plant_name'],
          onSaved: (value) => _plantName = value,
        ),
        JournalTextField(
          label: 'Deskripsi jurnal',
          multiline: true,
          initial: journal?.description ?? '',
          serverError: errors['description'],
          onSaved: (value) => _description = value,
        ),
        JournalTextField(
          label: 'Media tanam',
          initial: journal?.growingMedium ?? '',
          serverError: errors['growing_medium'],
          onSaved: (value) => _medium = value,
        ),
        JournalTextField(
          label: 'Lokasi',
          initial: journal?.location ?? '',
          serverError: errors['location'],
          onSaved: (value) => _location = value,
        ),
        JournalTextField(
          label: 'URL foto sampul',
          url: true,
          initial: journal?.thumbnail ?? '',
          serverError: errors['thumbnail'],
          onSaved: (value) => _thumbnail = value,
        ),
        JournalChoiceField(
          label: 'Status tanaman',
          choices: const {'aktif': 'Aktif', 'panen': 'Panen', 'gagal': 'Gagal'},
          initial: journal?.status ?? 'aktif',
          serverError: errors['status'],
          onSaved: (value) => _status = value,
        ),
        FormField<bool>(
          initialValue: journal?.isPublic ?? false,
          onSaved: (value) => _public = value!,
          builder: (field) => SwitchListTile(
            title: const Text('Jurnal publik'),
            subtitle: Text(
              errors['is_public'] ??
                  (field.value!
                      ? 'Dapat dibaca oleh komunitas Tanampedia.'
                      : 'Hanya kamu yang dapat membaca jurnal ini.'),
            ),
            contentPadding: EdgeInsets.zero,
            value: field.value!,
            onChanged: field.didChange,
          ),
        ),
      ],
    );
  }
}
