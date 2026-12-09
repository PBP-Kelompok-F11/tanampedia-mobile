import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';

class ArboretumHeader extends StatelessWidget {
  const ArboretumHeader({required this.subtitle, super.key});

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    // The gradient runs behind the status bar, so its height is added here.
    final statusBarHeight = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, 8 + statusBarHeight, 16, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [BaseColors.primary600, BaseColors.primary800],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_rounded, color: BaseColors.white100),
              ),
              const SizedBox(width: 4),
              Text(
                'ARboretum',
                style: FontTheme.headlineMedium.copyWith(color: BaseColors.white100),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Text(
              subtitle,
              style: FontTheme.bodyMedium.copyWith(color: BaseColors.white80),
            ),
          ),
        ],
      ),
    );
  }
}
