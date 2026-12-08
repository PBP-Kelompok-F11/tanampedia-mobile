import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';

String journalDate(DateTime? value) {
  if (value == null) return 'Tanggal tidak tersedia';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return '${value.day} ${months[value.month - 1]} ${value.year}';
}

String journalStatusLabel(String status) => switch (status) {
  'aktif' => 'Aktif',
  'panen' => 'Panen',
  'gagal' => 'Gagal',
  'all' => 'Semua',
  _ => 'Status lain',
};

class JournalStatusBadge extends StatelessWidget {
  const JournalStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (foreground, background) = switch (status) {
      'aktif' => (BaseColors.primary700, BaseColors.primary50),
      'gagal' => (BaseColors.red700, BaseColors.red50),
      _ => (BaseColors.grey700, BaseColors.grey100),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          journalStatusLabel(status),
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class JournalVisibilityBadge extends StatelessWidget {
  const JournalVisibilityBadge({super.key, required this.isPublic});

  final bool isPublic;

  @override
  Widget build(BuildContext context) {
    final foreground = isPublic ? BaseColors.primary700 : BaseColors.grey700;
    final background = isPublic ? BaseColors.primary50 : BaseColors.grey100;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPublic ? Icons.public_rounded : Icons.lock_outline_rounded,
              size: 14,
              color: foreground,
            ),
            const SizedBox(width: 5),
            Text(
              isPublic ? 'Publik' : 'Pribadi',
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class JournalLikeButton extends StatelessWidget {
  const JournalLikeButton({
    super.key,
    required this.liked,
    required this.count,
    required this.onPressed,
  });

  final bool liked;
  final int count;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final label = liked ? 'Batalkan suka' : 'Sukai jurnal';
    return Semantics(
      button: true,
      enabled: onPressed != null,
      toggled: liked,
      label: '$label, $count suka',
      onTap: onPressed,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: TextButton.icon(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: BaseColors.primary700,
            minimumSize: const Size(48, 48),
          ),
          icon: Icon(
            liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: 20,
          ),
          label: Text('$count'),
        ),
      ),
    );
  }
}
