import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';
import 'package:tanampedia/core/widgets/profile_avatar.dart';
import 'package:tanampedia/core/widgets/status_bar_style.dart';
import 'package:tanampedia/features/auth/data/models/profile.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';
import 'package:tanampedia/features/leaderboard/data/leaderboard_repository.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final LeaderboardRepository _leaderboardRepository = LeaderboardRepository();
  final GlobalKey _headerKey = GlobalKey();
  int? _rank;

  @override
  void initState() {
    super.initState();
    _loadRank();
  }

  Future<void> _loadRank() async {
    final me = context.read<AuthController>().profile;
    if (me == null) return;

    try {
      final ranking = await _leaderboardRepository.getRanking();
      final index = ranking.indexWhere(
        (p) => (me.id != null && p.id == me.id) || p.username == me.username,
      );
      if (!mounted) return;
      setState(() {
        _rank = index == -1 ? null : index + 1;
      });
    } catch (_) {
      // Rank is a nice-to-have on this page; leaderboard has its own
      // dedicated error handling, so fail silently here.
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final profile = auth.profile;

    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final statusBarHeight = MediaQuery.paddingOf(context).top;

    return ScrollAwareHeaderStatusBar(
      headerKey: _headerKey,
      child: Scaffold(
        backgroundColor: BaseColors.surface,
        body: SafeArea(
          top: false,
          bottom: false,
          child: SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(profile, statusBarHeight),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              icon: Icons.eco_rounded,
                              value: '${profile.pediaPoints}',
                              label: 'PediaPoint',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.military_tech_rounded,
                              value: profile.level,
                              label: 'Level',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.leaderboard_rounded,
                              value: _rank != null ? '#$_rank' : '-',
                              label: 'Peringkat',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      FilledButton.tonalIcon(
                        onPressed: () => context.push('/profile/edit'),
                        icon: const Icon(Icons.edit_rounded),
                        label: const Text('Edit Profil'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () =>
                            context.read<AuthController>().logout(),
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('Keluar'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Profile profile, double statusBarHeight) {
    final hasBio = profile.bio != null && profile.bio!.trim().isNotEmpty;

    // The gradient runs behind the status bar, so its height is added here.
    return Container(
      key: _headerKey,
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, 8 + statusBarHeight, 16, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [BaseColors.primary600, BaseColors.primary800],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: BaseColors.white100,
                ),
              ),
              Text(
                'Profil',
                style: FontTheme.headlineMedium.copyWith(
                  color: BaseColors.white100,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              border: Border.fromBorderSide(
                BorderSide(color: BaseColors.white60, width: 2),
              ),
            ),
            child: ProfileAvatar(
              imageUrl: profile.profilePictureUrl,
              radius: 48,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            profile.displayName,
            style: FontTheme.headlineMedium.copyWith(
              color: BaseColors.white100,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            '@${profile.username}',
            style: FontTheme.bodyMedium.copyWith(color: BaseColors.white70),
          ),
          if (hasBio) ...[
            const SizedBox(height: 10),
            Text(
              profile.bio!,
              textAlign: TextAlign.center,
              style: FontTheme.bodySmall.copyWith(color: BaseColors.white80),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: BaseColors.raised,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BaseColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: BaseColors.primary700),
          const SizedBox(height: 8),
          Text(
            value,
            style: FontTheme.titleMedium.copyWith(
              color: BaseColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: FontTheme.bodySmall.copyWith(
              color: BaseColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
