import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/features/journal/data/journal_repository.dart';

/// Shared submission and field-error handling for journal and entry forms.
class JournalEditor extends StatefulWidget {
  const JournalEditor({
    required this.title,
    required this.submitLabel,
    required this.successMessage,
    required this.fields,
    required this.onSave,
    super.key,
  });

  final String title;
  final String submitLabel;
  final String successMessage;
  final List<Widget> Function(Map<String, String> errors) fields;
  final Future<void> Function() onSave;

  @override
  State<JournalEditor> createState() => _JournalEditorState();
}

class _JournalEditorState extends State<JournalEditor> {
  final _form = GlobalKey<FormState>();
  bool _submitting = false;
  String? _error;
  Map<String, String> _fieldErrors = {};

  Future<void> _submit() async {
    if (_submitting) return;
    final invalid = _form.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      await Scrollable.ensureVisible(invalid.first.context, alignment: 0.25);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    _form.currentState!.save();
    setState(() {
      _submitting = true;
      _error = null;
      _fieldErrors = {};
    });
    try {
      await widget.onSave();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(widget.successMessage)));
      context.pop(true);
    } on JournalValidationException catch (error) {
      if (mounted) {
        setState(() {
          _fieldErrors = error.fields;
          _error = error.message;
        });
      }
    } on JournalAuthException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_submitting,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          automaticallyImplyLeading: false,
          leading: _submitting
              ? null
              : IconButton(
                  tooltip: 'Kembali',
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back),
                ),
        ),
        body: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Form(
                key: _form,
                onChanged: () {
                  if (_error != null || _fieldErrors.isNotEmpty) {
                    setState(() {
                      _fieldErrors = {};
                      _error = null;
                    });
                  }
                },
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: AbsorbPointer(
                    absorbing: _submitting,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 18,
                      children: [
                        ...widget.fields(_fieldErrors),
                        if (_error != null)
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _error!,
                              style: const TextStyle(color: BaseColors.red800),
                            ),
                          ),
                        FilledButton(
                          onPressed: _submitting ? null : _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: BaseColors.primary700,
                            minimumSize: const Size(0, 48),
                          ),
                          child: _submitting
                              ? const SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    semanticsLabel: 'Menyimpan',
                                  ),
                                )
                              : Text(widget.submitLabel),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class JournalTextField extends StatelessWidget {
  const JournalTextField({
    required this.label,
    required this.onSaved,
    this.initial = '',
    this.requiredField = false,
    this.multiline = false,
    this.url = false,
    this.serverError,
    super.key,
  });

  final String label;
  final String initial;
  final bool requiredField;
  final bool multiline;
  final bool url;
  final String? serverError;
  final ValueChanged<String> onSaved;

  String? _validate(String? input) {
    final value = (input ?? '').trim();
    if (requiredField && value.isEmpty) {
      return 'Lengkapi ${label.toLowerCase()}.';
    }
    if (!multiline && value.runes.length > 200) {
      return 'Gunakan maksimal 200 karakter.';
    }
    if (url && value.isNotEmpty) {
      final uri = Uri.tryParse(value);
      if (uri == null ||
          !(uri.isScheme('http') || uri.isScheme('https')) ||
          uri.host.isEmpty ||
          RegExp(r'\s').hasMatch(value)) {
        return 'Masukkan URL foto yang dimulai dengan http:// atau https://.';
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initial,
      validator: _validate,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      onSaved: (value) => onSaved((value ?? '').trim()),
      textCapitalization: url
          ? TextCapitalization.none
          : TextCapitalization.sentences,
      autocorrect: !url,
      keyboardType: url
          ? TextInputType.url
          : multiline
          ? TextInputType.multiline
          : TextInputType.text,
      minLines: multiline ? 3 : 1,
      maxLines: multiline ? null : 1,
      decoration: InputDecoration(
        labelText: requiredField ? '$label *' : label,
        helperText: url
            ? 'Tautan foto HTTP atau HTTPS, maksimal 200 karakter.'
            : null,
        helperMaxLines: 3,
        alignLabelWithHint: multiline,
        errorText: serverError,
        errorMaxLines: 4,
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: BaseColors.raised,
      ),
    );
  }
}

class JournalChoiceField extends StatelessWidget {
  const JournalChoiceField({
    required this.label,
    required this.choices,
    required this.initial,
    required this.onSaved,
    this.serverError,
    super.key,
  });

  final String label;
  final Map<String, String> choices;
  final String? initial;
  final String? serverError;
  final ValueChanged<String> onSaved;

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: initial,
      validator: (value) =>
          value == null ? 'Pilih ${label.toLowerCase()}.' : null,
      onSaved: (value) => onSaved(value!),
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label *', style: Theme.of(context).textTheme.titleMedium),
          Wrap(
            spacing: 8,
            children: [
              for (final choice in choices.entries)
                ChoiceChip(
                  label: Text(choice.value),
                  selected: field.value == choice.key,
                  onSelected: (_) => field.didChange(choice.key),
                ),
            ],
          ),
          if ((field.errorText ?? serverError) case final String message)
            Text(message, style: const TextStyle(color: BaseColors.red800)),
        ],
      ),
    );
  }
}
