import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';
import 'package:tanampedia/features/quiz/data/models/quiz_option.dart';
import 'package:tanampedia/features/quiz/state/quiz_controller.dart';
import 'package:tanampedia/features/quiz/widgets/quiz_header.dart';
import 'package:tanampedia/features/quiz/widgets/quiz_option_tile.dart';
import 'package:tanampedia/features/quiz/widgets/quiz_result_card.dart';
import 'package:tanampedia/features/quiz/widgets/quiz_state_view.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key, this.controller});

  final QuizController? controller;

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  late final QuizController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ??
        QuizController(
          tokenProvider: () => context.read<AuthController>().token,
          onRewardReceived: () => context.read<AuthController>().bootstrap(),
        );
    _controller.addListener(_refresh);
    _controller.loadTodayQuiz();
  }

  @override
  void dispose() {
    _controller.removeListener(_refresh);
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BaseColors.surface,
      body: RefreshIndicator(
        onRefresh: _controller.loadTodayQuiz,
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
              _buildContent(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (_controller.state) {
      case QuizState.initial:
      case QuizState.loading:
        return const SizedBox(height: 420, child: QuizStateView.loading());
      case QuizState.error:
        return Padding(
          padding: const EdgeInsets.only(top: 80),
          child: QuizStateView.error(
            message: _controller.errorMessage,
            onRetry: _controller.loadTodayQuiz,
          ),
        );
      case QuizState.empty:
        return const SizedBox(height: 420, child: QuizStateView.empty());
      case QuizState.ready:
      case QuizState.submitting:
      case QuizState.result:
        return _buildQuizCard();
    }
  }

  Widget _buildQuizCard() {
    final question = _controller.question;
    final result = _controller.result;
    final options = result?.options ?? question?.options ?? const <QuizOption>[];
    final prompt = question?.prompt ?? result?.prompt ?? '';
    final submitted = _controller.state == QuizState.result;
    final submitting = _controller.state == QuizState.submitting;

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
            prompt,
            style: FontTheme.headlineMedium.copyWith(
              color: BaseColors.primary900,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pilih satu jawaban yang menurutmu paling tepat.',
            style: FontTheme.bodySmall.copyWith(color: BaseColors.textSecondary),
          ),
          const SizedBox(height: 16),
          for (final option in options) ...[
            if (option != options.first) const SizedBox(height: 10),
            QuizOptionTile(
              label: option.label,
              text: option.text,
              state: _optionState(option, result),
              onTap: submitted || submitting
                  ? null
                  : () => _controller.selectOption(option.id),
            ),
          ],
          const SizedBox(height: 18),
          if (submitted && result != null)
            QuizResultCard(
              isCorrect: result.isCorrect,
              pointsAwarded: result.pointsAwarded,
              explanation: result.explanation,
              nextResetLabel: _formatDate(_controller.nextReset),
              onRetry: _controller.retryQuiz,
            )
          else
            FilledButton(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: submitting || _controller.selectedOption == null
                  ? null
                  : _controller.submitAnswer,
              child: submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Kirim Jawaban'),
            ),
        ],
      ),
    );
  }

  QuizOptionVisualState _optionState(QuizOption option, dynamic result) {
    if (result != null) {
      if (option.id != result.selectedOption) return QuizOptionVisualState.normal;
      return result.isCorrect
          ? QuizOptionVisualState.correct
          : QuizOptionVisualState.wrong;
    }
    if (_controller.state == QuizState.submitting) {
      return option.id == _controller.selectedOption
          ? QuizOptionVisualState.selected
          : QuizOptionVisualState.disabled;
    }
    return option.id == _controller.selectedOption
        ? QuizOptionVisualState.selected
        : QuizOptionVisualState.normal;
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
        Text(
          '+${_controller.rewardPoints} PediaPoints',
          style: FontTheme.bodySmall.copyWith(
            color: BaseColors.primary700,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
