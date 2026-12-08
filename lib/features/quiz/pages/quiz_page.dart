import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';
import 'package:tanampedia/features/quiz/widgets/quiz_header.dart';
import 'package:tanampedia/features/quiz/widgets/quiz_option_tile.dart';
import 'package:tanampedia/features/quiz/widgets/quiz_result_card.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  static const int _rewardPoints = 10;

  static const List<_SampleQuestion> _sampleQuestions = [
    _SampleQuestion(
      prompt:
          'Waktu yang paling disarankan untuk menyiram tanaman di iklim tropis agar penguapan minimal adalah...',
      options: [
        'Tengah hari saat matahari terik',
        'Pagi hari sebelum matahari terik',
        'Tepat tengah malam',
        'Setiap satu jam sekali',
      ],
      correctIndex: 1,
      explanation:
          'Menyiram di pagi hari memberi waktu air meresap ke akar sebelum menguap oleh panas siang serta mengurangi risiko jamur di malam hari.',
    ),
    _SampleQuestion(
      prompt:
          'Campuran sekam bakar pada media tanam pot terutama berfungsi untuk...',
      options: [
        'Membuat media lebih padat dan kedap air',
        'Menggantikan seluruh kebutuhan cahaya matahari',
        'Meningkatkan porositas dan aerasi akar',
        'Menghilangkan kebutuhan penyiraman selamanya',
      ],
      correctIndex: 2,
      explanation:
          'Sekam bakar membantu menjaga rongga udara di media tanam sehingga drainase lancar dan akar tidak mudah busuk.',
    ),
  ];

  int _questionIndex = 0;
  int? _selectedIndex;
  bool _submitted = false;

  _SampleQuestion get _currentQuestion => _sampleQuestions[_questionIndex];

  bool get _isCorrect =>
      _submitted && _selectedIndex == _currentQuestion.correctIndex;

  Future<void> _resetDemo() async {
    setState(() {
      _questionIndex = (_questionIndex + 1) % _sampleQuestions.length;
      _selectedIndex = null;
      _submitted = false;
    });
  }

  void _selectOption(int index) {
    if (_submitted) return;
    setState(() => _selectedIndex = index);
  }

  void _submitAnswer() {
    if (_selectedIndex == null || _submitted) return;
    setState(() => _submitted = true);
  }

  void _retry() {
    setState(() {
      _questionIndex = (_questionIndex + 1) % _sampleQuestions.length;
      _selectedIndex = null;
      _submitted = false;
    });
  }

  QuizOptionVisualState _optionState(int index) {
    if (!_submitted) {
      return _selectedIndex == index
          ? QuizOptionVisualState.selected
          : QuizOptionVisualState.normal;
    }
    if (index == _currentQuestion.correctIndex) {
      return QuizOptionVisualState.correct;
    }
    if (index == _selectedIndex) {
      return QuizOptionVisualState.wrong;
    }
    return QuizOptionVisualState.normal;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BaseColors.surface,
      body: RefreshIndicator(
        onRefresh: _resetDemo,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            16,
            20,
            16,
            32 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const QuizHeader(),
              const SizedBox(height: 20),
              _buildQuizCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuizCard() {
    const labels = ['A', 'B', 'C', 'D'];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: BaseColors.raised,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: BaseColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCardHeader(),
          const SizedBox(height: 16),
          const Divider(height: 1, color: BaseColors.border),
          const SizedBox(height: 16),
          Text(
            _currentQuestion.prompt,
            style: FontTheme.headlineMedium.copyWith(
              color: BaseColors.primary900,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pilih satu jawaban yang menurutmu paling tepat.',
            style: FontTheme.bodySmall.copyWith(
              color: BaseColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < _currentQuestion.options.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            QuizOptionTile(
              label: labels[i],
              text: _currentQuestion.options[i],
              state: _optionState(i),
              onTap: _submitted ? null : () => _selectOption(i),
            ),
          ],
          const SizedBox(height: 18),
          if (_submitted)
            QuizResultCard(
              isCorrect: _isCorrect,
              pointsAwarded: _isCorrect ? _rewardPoints : 0,
              explanation: _currentQuestion.explanation,
              nextResetLabel: '08 Des 2026',
              onRetry: _retry,
            )
          else ...[
            FilledButton(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _selectedIndex == null ? null : _submitAnswer,
              child: const Text('Kirim Jawaban'),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: BaseColors.primary50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Jawaban benar akan menambahkan $_rewardPoints PediaPoints; jawaban salah tidak menambahkan PediaPoints. Jika menjawab benar, terdapat jeda waktu hingga hari berikutnya.',
                style: FontTheme.bodySmall.copyWith(
                  color: BaseColors.primary700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCardHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Tantangan Hari Ini',
          style: FontTheme.labelLarge.copyWith(
            color: BaseColors.primary700,
            fontWeight: FontWeight.w700,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: BaseColors.primary50,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.eco_rounded,
                size: 16,
                color: BaseColors.primary700,
              ),
              const SizedBox(width: 6),
              Text(
                '+$_rewardPoints PediaPoints',
                style: FontTheme.bodySmall.copyWith(
                  color: BaseColors.primary700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SampleQuestion {
  const _SampleQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}
