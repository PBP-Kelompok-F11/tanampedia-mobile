import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';

/// Page dots whose active pill stretches and fades smoothly while swiping.
class OnboardingPageDots extends StatelessWidget {
  const OnboardingPageDots({
    required this.count,
    required this.position,
    required this.onSelected,
    super.key,
  });

  final int count;

  /// Fractional page, e.g. 1.5 while halfway between the second and third.
  final double position;

  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final current = position.round().clamp(0, count - 1);

    return Semantics(
      label: 'Halaman ${current + 1} dari $count',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i++)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelected(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 10),
                  child: Container(
                    width: 8 + 18 * (1 - (position - i).abs()).clamp(0.0, 1.0),
                    height: 8,
                    decoration: BoxDecoration(
                      color: Color.lerp(
                        BaseColors.grey300,
                        BaseColors.primary,
                        (1 - (position - i).abs()).clamp(0.0, 1.0),
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
