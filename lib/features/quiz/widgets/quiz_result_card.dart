import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';

class QuizResultCard extends StatelessWidget {
  const QuizResultCard({
    required this.isCorrect,
    required this.pointsAwarded,
    required this.explanation,
    required this.nextResetLabel,
    required this.onRetry,
    super.key,
  });

  final bool isCorrect;
  final int pointsAwarded;
  final String explanation;
  final String nextResetLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final background = isCorrect ? BaseColors.primary50 : BaseColors.red50;
    final border = isCorrect ? BaseColors.primary200 : BaseColors.red200;
    final foreground = isCorrect ? BaseColors.primary800 : BaseColors.red800;
    final headline = isCorrect
        ? 'Jawaban benar! +$pointsAwarded PediaPoints.'
        : 'Jawaban belum tepat. Tidak ada PediaPoints yang ditambahkan.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    isCorrect
                        ? Icons.check_circle_rounded
                        : Icons.info_outline_rounded,
                    color: foreground,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      headline,
                      style: FontTheme.bodyMedium.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                explanation,
                style: FontTheme.bodyMedium.copyWith(color: foreground),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (isCorrect)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: BaseColors.primary100,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: 18,
                  color: BaseColors.primary700,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Reward PediaPoints hari ini sudah diterima. Kesempatan berikutnya dibuka pukul 00.00 WIB ($nextResetLabel).',
                    style: FontTheme.bodySmall.copyWith(
                      color: BaseColors.primary700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          FilledButton.icon(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Coba Lagi'),
          ),
      ],
    );
  }
}
