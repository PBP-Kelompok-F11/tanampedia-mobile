import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';

class MainAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MainAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      actions: [SizedBox.shrink()],
      titleSpacing: 16,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image.asset('assets/icons/tanampedia-logo.png', height: 46),
              Text(
                "Tanampedia",
                style: FontTheme.headlineMedium.copyWith(
                  color: BaseColors.primary800,
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: () => Scaffold.of(context).openEndDrawer(),
            tooltip: 'Open profile menu',
            icon: const CircleAvatar(
              radius: 18,
              backgroundColor: BaseColors.primary100,
              child: Icon(Icons.person_rounded, color: BaseColors.primary700),
            ),
          ),
        ],
      ),
    );
  }
}
