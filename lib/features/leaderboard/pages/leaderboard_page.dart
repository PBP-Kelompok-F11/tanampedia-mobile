import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';
import 'package:tanampedia/core/widgets/status_bar_style.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';
import 'package:tanampedia/features/leaderboard/state/leaderboard_controller.dart';
import 'package:tanampedia/features/leaderboard/widgets/leaderboard_podium.dart';
import 'package:tanampedia/features/leaderboard/widgets/leaderboard_tile.dart';

class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({super.key});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  final LeaderboardController _controller = LeaderboardController();
  final GlobalKey _headerKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_refresh);
    _controller.loadRanking();
  }

  @override
  void dispose() {
    _controller.removeListener(_refresh);
    _controller.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final myUsername = context.watch<AuthController>().profile?.username;
    final statusBarHeight = MediaQuery.paddingOf(context).top;

    return ScrollAwareHeaderStatusBar(
      headerKey: _headerKey,
      child: Scaffold(
        backgroundColor: BaseColors.surface,
        body: RefreshIndicator(
          edgeOffset: statusBarHeight,
          onRefresh: _controller.loadRanking,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(statusBarHeight)),
              ..._buildContent(myUsername),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(double statusBarHeight) {
    final topThree = _controller.ranking.take(3).toList();

    // The gradient runs behind the status bar, so its height is added here.
    return Container(
      key: _headerKey,
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, 8 + statusBarHeight, 16, 24),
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
                'Leaderboard',
                style: FontTheme.headlineMedium.copyWith(color: BaseColors.white100),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Text(
              'Lihat siapa saja pekebun dengan PediaPoint terbanyak.',
              style: FontTheme.bodyMedium.copyWith(color: BaseColors.white80),
            ),
          ),
          if (topThree.length >= 2) ...[
            const SizedBox(height: 20),
            LeaderboardPodium(topThree: topThree),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildContent(String? myUsername) {
    final status = _controller.status;

    if (status == LeaderboardStatus.initial || status == LeaderboardStatus.loading) {
      return [
        const SliverFillRemaining(
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (status == LeaderboardStatus.error) {
      return [
        SliverFillRemaining(
          child: _LeaderboardErrorState(
            message: _controller.errorMessage,
            onRetry: _controller.loadRanking,
          ),
        ),
      ];
    }

    if (_controller.ranking.isEmpty) {
      return [
        const SliverFillRemaining(
          child: _LeaderboardEmptyState(),
        ),
      ];
    }

    // The podium already covers rank 1-3; the list below only needs rank 4+.
    final rest = _controller.ranking.length > 3
        ? _controller.ranking.sublist(3)
        : const [];

    if (rest.isEmpty) {
      return const [];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        sliver: SliverList.separated(
          itemCount: rest.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final profile = rest[index];
            return LeaderboardTile(
              rank: index + 4,
              profile: profile,
              isCurrentUser: myUsername != null && profile.username == myUsername,
            );
          },
        ),
      ),
    ];
  }
}

class _LeaderboardErrorState extends StatelessWidget {
  const _LeaderboardErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 52, color: BaseColors.primary600),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LeaderboardEmptyState extends StatelessWidget {
  const _LeaderboardEmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events_outlined, size: 52, color: BaseColors.primary400),
            SizedBox(height: 12),
            Text('Belum ada pekebun di leaderboard.', textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
