import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';
import 'package:tanampedia/core/widgets/profile_avatar.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';

class MainAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MainAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final profilePictureUrl = context.watch<AuthController>().profile?.profilePictureUrl;

    return AppBar(
      automaticallyImplyLeading: false,
      actions: [SizedBox.shrink()],
      titleSpacing: 16,
      elevation: 4,
      scrolledUnderElevation: 4,
      shadowColor: BaseColors.black30,
      surfaceTintColor: Colors.transparent,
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
            icon: ProfileAvatar(imageUrl: profilePictureUrl, radius: 18),
          ),
        ],
      ),
    );
  }
}
