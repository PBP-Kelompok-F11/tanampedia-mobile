import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';

class QuizHeader extends StatelessWidget {
  const QuizHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: BaseColors.primary100,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.quiz_rounded,
                size: 18,
                color: BaseColors.primary700,
              ),
              const SizedBox(width: 8),
              Text(
                'Kuis Harian',
                style: FontTheme.labelLarge.copyWith(
                  color: BaseColors.primary700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Uji Pengetahuan Berkebunmu!',
          textAlign: TextAlign.center,
          style: FontTheme.headlineLarge.copyWith(
            color: BaseColors.primary900,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Jawab kuis seputar tanaman dan berkebun untuk mendapatkan PediaPoints setiap hari.',
          textAlign: TextAlign.center,
          style: FontTheme.bodyMedium.copyWith(
            color: BaseColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
