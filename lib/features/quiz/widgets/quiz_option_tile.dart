import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';

enum QuizOptionVisualState { normal, selected, correct, wrong, disabled }

class QuizOptionTile extends StatelessWidget {
  const QuizOptionTile({
    required this.label,
    required this.text,
    required this.state,
    required this.onTap,
    super.key,
  });

  final String label;
  final String text;
  final QuizOptionVisualState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = _resolveStyle(state);

    return Material(
      color: style.backgroundColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: style.borderColor,
              width: state == QuizOptionVisualState.normal ? 1 : 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: style.badgeBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  label,
                  style: FontTheme.labelLarge.copyWith(
                    color: style.badgeForeground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: FontTheme.bodyMedium.copyWith(
                    color: style.textColor,
                    fontWeight: state == QuizOptionVisualState.normal
                        ? FontWeight.w500
                        : FontWeight.w600,
                  ),
                ),
              ),
              if (style.statusText != null) ...[
                const SizedBox(width: 8),
                Icon(style.statusIcon, size: 18, color: style.statusColor),
                const SizedBox(width: 4),
                Text(
                  style.statusText!,
                  style: FontTheme.labelLarge.copyWith(
                    color: style.statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  _OptionStyle _resolveStyle(QuizOptionVisualState value) {
    switch (value) {
      case QuizOptionVisualState.selected:
        return const _OptionStyle(
          backgroundColor: BaseColors.primary50,
          borderColor: BaseColors.primary500,
          badgeBackground: BaseColors.primary500,
          badgeForeground: BaseColors.white100,
          textColor: BaseColors.primary900,
        );
      case QuizOptionVisualState.correct:
        return const _OptionStyle(
          backgroundColor: BaseColors.primary100,
          borderColor: BaseColors.primary500,
          badgeBackground: BaseColors.primary600,
          badgeForeground: BaseColors.white100,
          textColor: BaseColors.primary800,
          statusText: 'Benar',
          statusIcon: Icons.check_circle_rounded,
          statusColor: BaseColors.primary700,
        );
      case QuizOptionVisualState.wrong:
        return const _OptionStyle(
          backgroundColor: BaseColors.red50,
          borderColor: BaseColors.red500,
          badgeBackground: BaseColors.red500,
          badgeForeground: BaseColors.white100,
          textColor: BaseColors.red800,
          statusText: 'Salah',
          statusIcon: Icons.cancel_rounded,
          statusColor: BaseColors.red700,
        );
      case QuizOptionVisualState.normal:
        return const _OptionStyle(
          backgroundColor: BaseColors.raised,
          borderColor: BaseColors.border,
          badgeBackground: BaseColors.grey100,
          badgeForeground: BaseColors.grey700,
          textColor: BaseColors.grey800,
        );
      case QuizOptionVisualState.disabled:
        return const _OptionStyle(
          backgroundColor: BaseColors.grey50,
          borderColor: BaseColors.border,
          badgeBackground: BaseColors.grey100,
          badgeForeground: BaseColors.grey500,
          textColor: BaseColors.grey500,
        );
    }
  }
}

class _OptionStyle {
  const _OptionStyle({
    required this.backgroundColor,
    required this.borderColor,
    required this.badgeBackground,
    required this.badgeForeground,
    required this.textColor,
    this.statusText,
    this.statusIcon,
    this.statusColor,
  });

  final Color backgroundColor;
  final Color borderColor;
  final Color badgeBackground;
  final Color badgeForeground;
  final Color textColor;
  final String? statusText;
  final IconData? statusIcon;
  final Color? statusColor;
}
