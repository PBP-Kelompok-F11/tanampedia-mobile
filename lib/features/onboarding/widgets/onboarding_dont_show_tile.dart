import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';

class OnboardingDontShowTile extends StatelessWidget {
  const OnboardingDontShowTile({required this.value, required this.onChanged, super.key});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Material(
        color: BaseColors.primary50,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: BaseColors.primary200),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => onChanged(!value),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: BaseColors.primary100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.visibility_off_rounded,
                    size: 20,
                    color: BaseColors.primary700,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jangan tampilkan lagi',
                        style: FontTheme.titleMedium.copyWith(
                          fontSize: 14,
                          color: BaseColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tidak muncul saat aplikasi dibuka. Buka lagi lewat menu Panduan.',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: FontTheme.bodySmall.copyWith(
                          fontSize: 11.5,
                          color: BaseColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(value: value, onChanged: onChanged),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
