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
import 'package:tanampedia/features/forum/pages/question_forum.dart';
import 'package:tanampedia/features/forum/widgets/answer_card.dart';
import 'package:tanampedia/features/forum/widgets/author_header.dart';

class QuestionDetail extends StatefulWidget {
  const QuestionDetail({
    super.key,
    required this.question,
  });

  final Question question;

  @override
  State<QuestionDetail> createState() => _QuestionDetailState();
}

class _QuestionDetailState extends State<QuestionDetail> {
  final _apiClient = ApiClient();
  final _replyController = TextEditingController();

  late Question _question;
  List<Answer> _answers = [];
  bool _isLoadingAnswers = true;
  bool _isPostingAnswer = false;
  bool _isDeletingQuestion = false;
  bool _hasChanged = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _question = widget.question;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAnswers());
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _loadAnswers() async {
    final questionId = _question.id;
    if (questionId == null) {
      setState(() => _isLoadingAnswers = false);
      return;
    }

    final token = context.read<AuthController>().token;
    setState(() {
      _isLoadingAnswers = true;
      _errorMessage = '';
    });

    try {
      final data = await _apiClient.getJson(
        ApiConstants.forumQuestionAnswersPath(questionId),
        token: token,
      );
      final rawList = (data['results'] as List<dynamic>?) ?? [];
      if (!mounted) return;
      setState(() {
        _answers = rawList
            .map((e) => Answer.fromJson(e as Map<String, dynamic>))
            .toList();
        _isLoadingAnswers = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoadingAnswers = false;
      });
    }
  }

  Future<void> _submitAnswer() async {
    final content = _replyController.text.trim();
    final questionId = _question.id;
    if (content.isEmpty || questionId == null || _isPostingAnswer) return;

    FocusScope.of(context).unfocus();
    final token = context.read<AuthController>().token;
    setState(() => _isPostingAnswer = true);

    try {
      final responseData = await _apiClient.postJson(
        ApiConstants.forumQuestionAnswersPath(questionId),
        body: {'content': content},
        token: token,
      );
      final createdAnswer = Answer.fromJson(responseData);
      if (!mounted) return;
      _replyController.clear();
      setState(() {
        _answers = [createdAnswer, ..._answers];
        _isPostingAnswer = false;
        _hasChanged = true;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isPostingAnswer = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  Future<void> _editQuestion() async {
    final updated = await Navigator.of(context).push<Question>(
      MaterialPageRoute(
        builder: (_) => QuestionFormPage(existingQuestion: _question),
      ),
    );
    if (updated != null && mounted) {
      setState(() {
        _question = updated;
        _hasChanged = true;
      });
    }
  }

  Future<void> _deleteQuestion() async {
    final questionId = _question.id;
    if (questionId == null || _isDeletingQuestion) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Pertanyaan?'),
        content: const Text(
          'Semua jawaban pada pertanyaan ini juga akan ikut terhapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: BaseColors.red600),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final token = context.read<AuthController>().token;
    setState(() => _isDeletingQuestion = true);

    try {
      await _apiClient.postJson(
        ApiConstants.forumQuestionDetailPath(questionId),
        body: {'_method': 'DELETE'},
        token: token,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isDeletingQuestion = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pop(_hasChanged);
        }
      },
      child: Scaffold(
        backgroundColor: BaseColors.surface,
        body: SafeArea(
          child: Column(
            children: [
              // Top bar ("Diskusi Forum Komunitas" + "Tutup")
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  color: BaseColors.raised,
                  border: Border(bottom: BorderSide(color: BaseColors.border)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Diskusi Forum Komunitas',
                      style: FontTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: BaseColors.textPrimary,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).pop(_hasChanged),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: BaseColors.grey700,
                        side: const BorderSide(color: BaseColors.border),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.close_rounded, size: 16),
                      label: Text(
                        'Tutup',
                        style: FontTheme.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: BaseColors.grey700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Scrollable Question + Answers body
              Expanded(
                child: RefreshIndicator(
                  color: const Color(0xFF1E4D2B),
                  onRefresh: _loadAnswers,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    children: [
                      // Main Question Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: BaseColors.raised,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: BaseColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEAF5EC),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'TANYA JAWAB',
                                    style: FontTheme.labelSmall.copyWith(
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.6,
                                      color: const Color(0xFF1E4D2B),
                                    ),
                                  ),
                                ),
                                if (_question.isAuthor)
                                  Row(
                                    children: [
                                      TextButton.icon(
                                        onPressed: _isDeletingQuestion
                                            ? null
                                            : _editQuestion,
                                        style: TextButton.styleFrom(
                                          foregroundColor: const Color(0xFF1E4D2B),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 16,
                                        ),
                                        label: Text(
                                          'Edit',
                                          style: FontTheme.bodySmall.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF1E4D2B),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      TextButton.icon(
                                        onPressed: _isDeletingQuestion
                                            ? null
                                            : _deleteQuestion,
                                        style: TextButton.styleFrom(
                                          foregroundColor: BaseColors.red600,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          size: 16,
                                        ),
                                        label: Text(
                                          'Hapus',
                                          style: FontTheme.bodySmall.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: BaseColors.red600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            AuthorHeader(
                              profile: _question.author,
                              createdAt: _question.createdAt,
                              avatarRadius: 22,
                              isOwner: _question.isAuthor,
                              showOwnerBadge: true,
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Divider(height: 1, color: BaseColors.grey100),
                            ),
                            Text(
                              _question.title,
                              style: FontTheme.headlineMedium.copyWith(
                                fontWeight: FontWeight.bold,
                                color: BaseColors.textPrimary,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _question.content,
                              style: FontTheme.bodyMedium.copyWith(
                                color: BaseColors.grey700,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Answers Section Header
                      Text(
                        'Jawaban (${_answers.length})',
                        style: FontTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: BaseColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),

                      if (_isLoadingAnswers)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF1E4D2B),
                            ),
                          ),
                        )
                      else if (_errorMessage.isNotEmpty) ...[
                        AppErrorBanner(message: _errorMessage),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: _loadAnswers,
                          child: const Text('Coba Lagi'),
                        ),
                      ] else if (_answers.isEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 28,
                          ),
                          decoration: BoxDecoration(
                            color: BaseColors.raised,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: BaseColors.border),
                          ),
                          child: Text(
                            'Belum ada jawaban. Jadilah yang pertama membantu!',
                            textAlign: TextAlign.center,
                            style: FontTheme.bodySmall.copyWith(
                              color: BaseColors.textSecondary,
                            ),
                          ),
                        )
                      else
                        ..._answers.map(
                          (ans) => AnswerCard(
                            key: ValueKey(ans.id ?? ans.hashCode),
                            questionId: _question.id!,
                            answer: ans,
                            onDeleted: (deletedId) {
                              setState(() {
                                _answers.removeWhere((a) => a.id == deletedId);
                                _hasChanged = true;
                              });
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Sticky Bottom Reply Composer ("Tulis jawaban")
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: const BoxDecoration(
                  color: BaseColors.raised,
                  border: Border(top: BorderSide(color: BaseColors.border)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _replyController,
                        minLines: 1,
                        maxLines: 4,
                        style: FontTheme.bodyMedium.copyWith(
                          color: BaseColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Tulis jawaban atau solusi Anda...',
                          hintStyle: FontTheme.bodySmall.copyWith(
                            color: BaseColors.grey500,
                          ),
                          filled: true,
                          fillColor: const Color(0xFFDCF2E3),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFF1E4D2B),
                              width: 1.2,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFF1E4D2B),
                              width: 1.8,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: _isPostingAnswer ? null : _submitAnswer,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF1E4D2B),
                        foregroundColor: BaseColors.white100,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isPostingAnswer
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: BaseColors.white100,
                              ),
                            )
                          : Text(
                              'Kirim',
                              style: FontTheme.labelLarge.copyWith(
                                color: BaseColors.white100,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}