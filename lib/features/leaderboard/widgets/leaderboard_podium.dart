import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';
import 'package:tanampedia/core/widgets/profile_avatar.dart';
import 'package:tanampedia/features/auth/data/models/profile.dart';

/// Podium for the top 3 ranked profiles, shown in the classic 2nd-1st-3rd
/// order with the 1st place slot raised above the others.
class LeaderboardPodium extends StatelessWidget {
  const LeaderboardPodium({required this.topThree, super.key});

  final List<Profile> topThree;

  @override
  Widget build(BuildContext context) {
    final first = _profileAt(topThree, 0);
    final second = _profileAt(topThree, 1);
    final third = _profileAt(topThree, 2);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: _PodiumSlot(rank: 2, profile: second, height: 112),
        ),
        Expanded(
          child: _PodiumSlot(rank: 1, profile: first, height: 148),
        ),
        Expanded(
          child: _PodiumSlot(rank: 3, profile: third, height: 88),
        ),
      ],
    );
  }

  Profile? _profileAt(List<Profile> profiles, int index) {
    return index < profiles.length ? profiles[index] : null;
  }
}

class _PodiumSlot extends StatelessWidget {
  const _PodiumSlot({required this.rank, required this.profile, required this.height});

  final int rank;
  final Profile? profile;
  final double height;

  static const Map<int, Color> _medalColors = {
    1: Color(0xFFFFD66B),
    2: Color(0xFFD6DEE8),
    3: Color(0xFFE2B288),
  };

  @override
  Widget build(BuildContext context) {
    if (profile == null) {
      return const SizedBox.shrink();
    }

    final medalColor = _medalColors[rank]!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (rank == 1) const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFD66B), size: 28),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: medalColor, width: 3)),
          child: ProfileAvatar(imageUrl: profile!.profilePictureUrl, radius: rank == 1 ? 34 : 26),
        ),
        const SizedBox(height: 8),
        Text(
          profile!.displayName,
          style: FontTheme.labelLarge.copyWith(color: BaseColors.white100),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Text(
          '${profile!.pediaPoints} PediaPoint',
          style: FontTheme.labelSmall.copyWith(color: BaseColors.white70),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 10),
        Container(
          height: height,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: BaseColors.white20,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            border: Border(top: BorderSide(color: medalColor, width: 3)),
          ),
          alignment: Alignment.topCenter,
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            '#$rank',
            style: FontTheme.headlineMedium.copyWith(color: BaseColors.white100),
          ),
        ),
      ],
    );
  }
}
