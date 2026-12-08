import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';
import 'package:tanampedia/features/auth/data/models/profile.dart';

class AuthorHeader extends StatelessWidget {
  const AuthorHeader({
    super.key,
    required this.profile,
    required this.createdAt,
    this.avatarRadius = 20,
    this.isOwner = false,
    this.showOwnerBadge = false,
    this.trailing,
  });

  final Profile profile;
  final DateTime createdAt;
  final double avatarRadius;
  final bool isOwner;
  final bool showOwnerBadge;
  final Widget? trailing;

  static String formatRelativeTime(DateTime createdAt) {
    final diff = DateTime.now().difference(createdAt.toLocal());

    if (diff.inSeconds < 60) {
      return 'Baru saja';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes} menit yang lalu';
    } else if (diff.inHours < 24) {
      return '${diff.inHours} jam yang lalu';
    } else if (diff.inDays < 30) {
      return '${diff.inDays} hari yang lalu';
    } else if (diff.inDays < 365) {
      final months = (diff.inDays / 30).floor();
      return '$months bulan yang lalu';
    } else {
      final years = (diff.inDays / 365).floor();
      return '$years tahun yang lalu';
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayName = profile.displayName.trim().isNotEmpty
        ? profile.displayName.trim()
        : profile.username;
    final initials = displayName.isNotEmpty
        ? displayName.substring(0, displayName.length >= 2 ? 2 : 1).toUpperCase()
        : '?';
    final hasAvatar = profile.profilePictureUrl != null &&
        profile.profilePictureUrl!.trim().isNotEmpty;

    return Row(
      children: [
        CircleAvatar(
          radius: avatarRadius,
          backgroundColor: const Color(0xFFDCF2E3),
          backgroundImage: hasAvatar
              ? NetworkImage(profile.profilePictureUrl!.trim())
              : null,
          child: hasAvatar
              ? null
              : Text(
                  initials,
                  style: TextStyle(
                    color: const Color(0xFF1E4D2B),
                    fontWeight: FontWeight.bold,
                    fontSize: avatarRadius * 0.65,
                  ),
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FontTheme.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: BaseColors.textPrimary,
                      ),
                    ),
                  ),
                  if (profile.level.trim().isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF5EC),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: const Color(0xFFDCF2E3)),
                      ),
                      child: Text(
                        profile.level,
                        style: FontTheme.labelSmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1E4D2B),
                        ),
                      ),
                    ),
                  ],
                  if (showOwnerBadge && isOwner) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E4D2B),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Milik Anda',
                        style: FontTheme.labelSmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: BaseColors.white100,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                formatRelativeTime(createdAt),
                style: FontTheme.bodySmall.copyWith(
                  color: BaseColors.textDisabled,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );
  }
}