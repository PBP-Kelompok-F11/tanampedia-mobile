import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/network/api_client.dart';
import 'package:tanampedia/core/network/api_exception.dart';
import 'package:tanampedia/core/constants/api_constants.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';
import 'package:tanampedia/core/widgets/app_error_banner.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';
import 'package:tanampedia/features/forum/data/model.dart';
import 'package:tanampedia/features/forum/widgets/question_card.dart';
import 'package:tanampedia/features/forum/pages/question_forum.dart';
import 'package:tanampedia/features/forum/pages/question_detail.dart';

class ForumPage extends StatefulWidget {
  const ForumPage({super.key});

  @override
  State<ForumPage> createState() => _ForumPageState();
}

class _ForumPageState extends State<ForumPage> {
  final TextEditingController _searchController = TextEditingController();
  final ApiClient _apiClient = ApiClient();

  List<Question> _questions = [];
  bool _isLoading = true;
  String _errorMessage = '';
  String _activeQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadQuestions());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    final token = context.read<AuthController>().token;
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final data = await _apiClient.getJson(
        ApiConstants.forumQuestionsPath,
        queryParameters: _activeQuery.isNotEmpty ? {'title': _activeQuery} : null,
        token: token,
      );
      final rawList = (data['results'] as List<dynamic>?) ?? [];
      if (!mounted) return;
      setState(() {
        _questions = rawList
            .map((e) => Question.fromJson(e as Map<String, dynamic>))
            .toList();
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    }
  }

  void _handleSearch() {
    FocusScope.of(context).unfocus();
    setState(() => _activeQuery = _searchController.text.trim());
    _loadQuestions();
  }

  void _handleReset() {
    FocusScope.of(context).unfocus();
    _searchController.clear();
    setState(() => _activeQuery = '');
    _loadQuestions();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final isLoggedIn = auth.status == AuthStatus.authenticated;

    return Scaffold(
      backgroundColor: BaseColors.surface,
      body: RefreshIndicator(
        color: BaseColors.primary700,
        onRefresh: _loadQuestions,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 110),
          children: [
            // 1. Header section
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Forum Diskusi Komunitas',
                        style: FontTheme.headlineLarge.copyWith(
                          color: BaseColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tanya jawab dan berbagi ilmu seputar pertanian mandiri',
                        style: FontTheme.bodySmall.copyWith(
                          color: BaseColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: () async {
                    if (!isLoggedIn) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Silakan login terlebih dahulu untuk bertanya.'),
                        ),
                      );
                      return;
                    }
                    final created = await Navigator.of(context).push<Question>(
                      MaterialPageRoute(
                        builder: (_) => const QuestionFormPage(),
                      ),
                    );
                    if (created != null && mounted) {
                      _loadQuestions();
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: BaseColors.primary700,
                    foregroundColor: BaseColors.white100,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(
                    'Ajukan',
                    style: FontTheme.labelLarge.copyWith(color: BaseColors.white100),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // 2. Search bar row
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _handleSearch(),
                    style: FontTheme.bodyMedium.copyWith(color: BaseColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Cari berdasarkan judul pertanyaan kebun...',
                      hintStyle: FontTheme.bodySmall.copyWith(
                        color: BaseColors.textDisabled,
                      ),
                      filled: true,
                      fillColor: BaseColors.raised,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: BaseColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: BaseColors.primary700,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _handleSearch,
                  style: FilledButton.styleFrom(
                    backgroundColor: BaseColors.primary700,
                    foregroundColor: BaseColors.white100,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Cari',
                    style: FontTheme.labelLarge.copyWith(color: BaseColors.white100),
                  ),
                ),
                if (_activeQuery.isNotEmpty) ...[
                  const SizedBox(width: 4),
                  TextButton(
                    onPressed: _handleReset,
                    child: Text(
                      'Reset',
                      style: FontTheme.bodySmall.copyWith(
                        color: BaseColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 20),

            // 3. Questions feed
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: CircularProgressIndicator(color: BaseColors.primary700),
                ),
              )
            else if (_errorMessage.isNotEmpty) ...[
              AppErrorBanner(message: _errorMessage),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _loadQuestions,
                child: const Text('Coba Lagi'),
              ),
            ] else if (_questions.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
                decoration: BoxDecoration(
                  color: BaseColors.raised,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: BaseColors.border),
                ),
                child: Text(
                  _activeQuery.isNotEmpty
                      ? 'Tidak ada pertanyaan yang sesuai dengan "$_activeQuery".'
                      : 'Belum ada pertanyaan di forum ini.',
                  textAlign: TextAlign.center,
                  style: FontTheme.bodyMedium.copyWith(
                    color: BaseColors.textSecondary,
                  ),
                ),
              )
            else
              ..._questions.map(
                (q) => QuestionCard(
                  question: q,
                  onTap: () async {
                    final changed = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (_) => QuestionDetail(question: q),
                      ),
                    );
                    if (changed == true && mounted) {
                      _loadQuestions();
                    }
                  },
                ),
              ),

            const SizedBox(height: 12),

            // 4. Panduan Forum card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: BaseColors.raised,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: BaseColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Panduan Forum',
                    style: FontTheme.titleMedium.copyWith(
                      color: BaseColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const _GuideBullet(
                    text: 'Gunakan fitur pencarian sebelum membuat pertanyaan.',
                  ),
                  const _GuideBullet(
                    text: 'Hormati sesama urban farmer dalam berdiskusi.',
                  ),
                  const _GuideBullet(
                    text: 'Sertakan detail kondisi tanaman sejelas mungkin.',
                  ),
                  const _GuideBullet(
                    text: 'Beri upvote pada jawaban solutif (+1 PediaPoint).',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideBullet extends StatelessWidget {
  const _GuideBullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: FontTheme.bodySmall.copyWith(
              color: BaseColors.textSecondary,
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: FontTheme.bodySmall.copyWith(
                color: BaseColors.textSecondary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}