import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/base_colors.dart';

class ProfileAvatar extends StatefulWidget {
  const ProfileAvatar({required this.imageUrl, this.radius = 24, super.key});

  final String? imageUrl;
  final double radius;

  @override
  State<ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<ProfileAvatar> {
  bool _failedToLoad = false;

  @override
  void didUpdateWidget(covariant ProfileAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _failedToLoad = false;
    }
  }

  bool get _hasImage =>
      !_failedToLoad && widget.imageUrl != null && widget.imageUrl!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.radius * 2,
      height: widget.radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: BaseColors.primary100,
        border: Border.all(color: BaseColors.primary200, width: 2),
      ),
      child: ClipOval(
        child: _hasImage
            ? Image.network(
                widget.imageUrl!,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                errorBuilder: (context, error, stackTrace) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      setState(() => _failedToLoad = true);
                    }
                  });
                  return _placeholderIcon();
                },
              )
            : _placeholderIcon(),
      ),
    );
  }

  Widget _placeholderIcon() {
    return Icon(Icons.person_rounded, size: widget.radius, color: BaseColors.primary700);
  }
}
