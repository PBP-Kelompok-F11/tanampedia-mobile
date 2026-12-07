import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/constants/api_constants.dart';
import 'package:tanampedia/core/network/api_client.dart';
import 'package:tanampedia/core/network/api_exception.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';
import 'package:tanampedia/core/widgets/app_error_banner.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';
import 'package:tanampedia/features/forum/data/model.dart';

class QuestionFormPage extends StatefulWidget {
  const QuestionFormPage({
    super.key,
    this.existingQuestion,
  });

  final Question? existingQuestion;

  bool get isEdit => existingQuestion != null;

  @override
  State<QuestionFormPage> createState() => _QuestionFormPageState();
}

class _QuestionFormPageState extends State<QuestionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _apiClient = ApiClient();

  late final TextEditingController _titleController;
  late final TextEditingController _contentController;

  bool _isSubmitting = false;
  String _errorMessage = '';
  Map<String, List<String>>? _fieldErrors;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.existingQuestion?.title ?? '',
    );
    _contentController = TextEditingController(
      text: widget.existingQuestion?.content ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();
    final token = context.read<AuthController>().token;

    setState(() {
      _isSubmitting = true;
      _errorMessage = '';
      _fieldErrors = null;
    });

    final payload = <String, dynamic>{
      'title': _titleController.text.trim(),
      'content': _contentController.text.trim(),
    };

    try {
      final Map<String, dynamic> responseData;
      if (widget.isEdit) {
        final questionId = widget.existingQuestion!.id;
        if (questionId == null) {
          throw const ApiException(message: 'ID pertanyaan tidak valid.');
        }
        responseData = await _apiClient.patchJson(
          ApiConstants.forumQuestionDetailPath(questionId),
          body: payload,
          token: token,
        );
      } else {
        responseData = await _apiClient.postJson(
          ApiConstants.forumQuestionsPath,
          body: payload,
          token: token,
        );
      }

      final savedQuestion = Question.fromJson(responseData);
      if (!mounted) return;
      Navigator.of(context).pop(savedQuestion);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _fieldErrors = e.fieldErrors;
        _isSubmitting = false;
      });
    }
  }

  InputDecoration _mintInputDecoration({
    required String hintText,
    String? errorText,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: FontTheme.bodySmall.copyWith(color: BaseColors.grey500),
      errorText: errorText,
      filled: true,
      fillColor: const Color(0xFFDCF2E3),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: BaseColors.grey800, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF1E4D2B), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: BaseColors.red600, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: BaseColors.red600, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AuthController>().profile;
    final displayName = (profile != null && profile.displayName.trim().isNotEmpty)
        ? profile.displayName.trim()
        : (profile?.username ?? 'Pengguna Tanampedia');
    final initials = displayName.isNotEmpty
        ? displayName.substring(0, displayName.length >= 2 ? 2 : 1).toUpperCase()
        : '?';
    final hasAvatar = profile?.profilePictureUrl != null &&
        profile!.profilePictureUrl!.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: BaseColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            // Back link (mirrors create_question.html)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF1E4D2B),
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                ),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: Text(
                  'Kembali ke forum diskusi',
                  style: FontTheme.bodySmall.copyWith(
                    color: const Color(0xFF1E4D2B),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Title & subtitle
            Text(
              widget.isEdit ? 'Edit Pertanyaan' : 'Buat Pertanyaan Baru',
              style: FontTheme.headlineLarge.copyWith(
                color: BaseColors.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Bagikan kendala tanaman, pertanyaan, dan cari solusi dari komunitas urban farming.',
              style: FontTheme.bodySmall.copyWith(
                color: BaseColors.textSecondary,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 20),

            // Main white form card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: BaseColors.raised,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: BaseColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Author banner
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: const Color(0xFFDCF2E3),
                          backgroundImage: hasAvatar
                              ? NetworkImage(profile.profilePictureUrl!.trim())
                              : null,
                          child: hasAvatar
                              ? null
                              : Text(
                                  initials,
                                  style: const TextStyle(
                                    color: Color(0xFF1E4D2B),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: FontTheme.labelLarge.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: BaseColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Pertanyaan akan dibagikan ke komunitas Tanampedia',
                                style: FontTheme.bodySmall.copyWith(
                                  color: BaseColors.textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 18),
                      child: Divider(height: 1, color: BaseColors.grey100),
                    ),

                    // Title field label + counter hint
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Judul pertanyaan *',
                          style: FontTheme.bodySmall.copyWith(
                            fontWeight: FontWeight.bold,
                            color: BaseColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Maksimal 100 karakter',
                          style: FontTheme.labelSmall.copyWith(
                            color: BaseColors.textDisabled,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _titleController,
                      maxLength: 100,
                      textInputAction: TextInputAction.next,
                      style: FontTheme.bodyMedium.copyWith(
                        color: BaseColors.textPrimary,
                      ),
                      decoration: _mintInputDecoration(
                        hintText:
                            'Contoh: Mengapa ujung daun selada hidroponik saya gosong?',
                        errorText: _fieldErrors?['title']?.first,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Judul pertanyaan wajib diisi.';
                        }
                        if (value.trim().length > 100) {
                          return 'Judul maksimal 100 karakter.';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 14),

                    // Content field label
                    Text(
                      'Isi pertanyaan *',
                      style: FontTheme.bodySmall.copyWith(
                        fontWeight: FontWeight.bold,
                        color: BaseColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _contentController,
                      minLines: 6,
                      maxLines: 10,
                      keyboardType: TextInputType.multiline,
                      style: FontTheme.bodyMedium.copyWith(
                        color: BaseColors.textPrimary,
                        height: 1.5,
                      ),
                      decoration: _mintInputDecoration(
                        hintText:
                            'Ceritakan kondisi tanaman, media tanam, intensitas sinar matahari, atau pupuk yang digunakan...',
                        errorText: _fieldErrors?['content']?.first,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Isi pertanyaan wajib diisi.';
                        }
                        return null;
                      },
                    ),

                    if (_errorMessage.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      AppErrorBanner(message: _errorMessage),
                    ],

                    const Padding(
                      padding: EdgeInsets.only(top: 20, bottom: 16),
                      child: Divider(height: 1, color: BaseColors.grey100),
                    ),

                    Text(
                      '* Wajib diisi sebelum dipublikasikan',
                      style: FontTheme.labelSmall.copyWith(
                        color: BaseColors.textDisabled,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Action buttons (Batal + Publikasikan)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: _isSubmitting
                              ? null
                              : () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: BaseColors.grey700,
                            side: const BorderSide(
                              color: BaseColors.grey400,
                              width: 1.5,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Batal',
                            style: FontTheme.bodySmall.copyWith(
                              fontWeight: FontWeight.w600,
                              color: BaseColors.grey700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        FilledButton(
                          onPressed: _isSubmitting ? null : _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF1E4D2B),
                            foregroundColor: BaseColors.white100,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: BaseColors.white100,
                                  ),
                                )
                              : Text(
                                  widget.isEdit
                                      ? 'Publikasikan Edit'
                                      : 'Publikasikan Pertanyaan',
                                  style: FontTheme.bodySmall.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: BaseColors.white100,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}