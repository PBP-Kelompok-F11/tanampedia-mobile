import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';
import 'package:tanampedia/core/widgets/profile_avatar.dart';
import 'package:tanampedia/features/auth/data/models/profile.dart';

class LeaderboardTile extends StatelessWidget {
  const LeaderboardTile({
    required this.rank,
    required this.profile,
    required this.isCurrentUser,
    super.key,
  });

  final int rank;
  final Profile profile;
  final bool isCurrentUser;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isCurrentUser ? BaseColors.primary100 : BaseColors.raised,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCurrentUser ? BaseColors.primary300 : BaseColors.border,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '$rank',
              textAlign: TextAlign.center,
              style: FontTheme.titleMedium.copyWith(color: BaseColors.textSecondary),
            ),
          ),
          const SizedBox(width: 10),
          ProfileAvatar(imageUrl: profile.profilePictureUrl, radius: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.displayName,
                  style: FontTheme.titleMedium.copyWith(color: BaseColors.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '@${profile.username}',
                  style: FontTheme.bodySmall.copyWith(color: BaseColors.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: BaseColors.primary50,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.eco_rounded, size: 14, color: BaseColors.primary700),
                const SizedBox(width: 4),
                Text(
                  '${profile.pediaPoints}',
                  style: FontTheme.labelSmall.copyWith(color: BaseColors.primary700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
