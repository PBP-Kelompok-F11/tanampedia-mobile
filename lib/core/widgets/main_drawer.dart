import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';
import 'package:tanampedia/core/widgets/profile_avatar.dart';
import 'package:tanampedia/core/widgets/status_bar_style.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';

class MainDrawer extends StatelessWidget {
  const MainDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return DarkHeaderStatusBar(child: _buildDrawer(context));
  }

  Widget _buildDrawer(BuildContext context) {
    final profile = context.watch<AuthController>().profile;

    // The header's gradient runs behind the status bar, so only the bottom is
    // kept clear by the SafeArea.
    return Drawer(
      backgroundColor: BaseColors.raised,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            _DrawerHeader(
              displayName: profile?.displayName ?? '',
              username: profile?.username ?? '',
              profilePictureUrl: profile?.profilePictureUrl,
              pediaPoints: profile?.pediaPoints ?? 0,
              level: profile?.level ?? '',
              statusBarHeight: MediaQuery.paddingOf(context).top,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
                children: [
                  _DrawerMenuItem(
                    icon: Icons.leaderboard_rounded,
                    iconColor: BaseColors.primary700,
                    iconBackground: BaseColors.primary100,
                    label: 'Leaderboard',
                    onTap: () => _navigate(context, '/leaderboard'),
                  ),
                  _DrawerMenuItem(
                    icon: Icons.view_in_ar_rounded,
                    iconColor: const Color(0xFF6D28D9),
                    iconBackground: const Color(0xFFEDE9FE),
                    label: 'ARboretum',
                    onTap: () => _navigate(context, '/arboretum'),
                  ),
                  _DrawerMenuItem(
                    icon: Icons.person_rounded,
                    iconColor: BaseColors.blue700,
                    iconBackground: BaseColors.blue100,
                    label: 'Profile',
                    onTap: () => _navigate(context, '/profile'),
                  ),
                  _DrawerMenuItem(
                    icon: Icons.tips_and_updates_rounded,
                    iconColor: BaseColors.grey700,
                    iconBackground: BaseColors.grey100,
                    label: 'Panduan',
                    onTap: () => _navigate(context, '/onboarding?replay=1'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: BaseColors.border),
            Padding(
              padding: const EdgeInsets.all(12),
              child: _DrawerMenuItem(
                icon: Icons.logout_rounded,
                iconColor: BaseColors.red700,
                iconBackground: BaseColors.red100,
                label: 'Logout',
                onTap: () {
                  Navigator.of(context).pop();
                  context.read<AuthController>().logout();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigate(BuildContext context, String location) {
    Navigator.of(context).pop();
    context.push(location);
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader({
    required this.displayName,
    required this.username,
    required this.profilePictureUrl,
    required this.pediaPoints,
    required this.level,
    required this.statusBarHeight,
  });

  final String displayName;
  final String username;
  final String? profilePictureUrl;
  final int pediaPoints;
  final String level;
  final double statusBarHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, 28 + statusBarHeight, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [BaseColors.primary600, BaseColors.primary800],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.fromBorderSide(
                    BorderSide(color: BaseColors.white60, width: 2),
                  ),
                ),
                child: ProfileAvatar(imageUrl: profilePictureUrl, radius: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: FontTheme.titleLarge.copyWith(color: BaseColors.white100),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@$username',
                      style: FontTheme.bodySmall.copyWith(color: BaseColors.white70),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _StatBadge(icon: Icons.eco_rounded, label: '$pediaPoints PediaPoint'),
              const SizedBox(width: 8),
              Flexible(
                child: _StatBadge(icon: Icons.military_tech_rounded, label: level),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: BaseColors.white20,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: BaseColors.white100),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: FontTheme.labelSmall.copyWith(color: BaseColors.white100),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerMenuItem extends StatelessWidget {
  const _DrawerMenuItem({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: FontTheme.titleMedium.copyWith(color: BaseColors.textPrimary),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: BaseColors.textDisabled),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
