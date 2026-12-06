import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';
import 'package:tanampedia/features/profile/pages/edit_profile_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final profile = auth.profile;

    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              _ProfileAvatar(imageUrl: profile.profilePictureUrl),
              const SizedBox(height: 16),
              Text(profile.displayName, style: FontTheme.headlineMedium),
              Text(
                '@${profile.username}',
                style: const TextStyle(color: BaseColors.textSecondary),
              ),
              if (profile.bio != null && profile.bio!.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(profile.bio!, textAlign: TextAlign.center),
              ],
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _StatTile(label: 'PediaPoint', value: '${profile.pediaPoints}'),
                      Container(width: 1, height: 40, color: BaseColors.border),
                      _StatTile(label: 'Level', value: profile.level),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => const EditProfilePage()));
                },
                icon: const Icon(Icons.edit_rounded),
                label: const Text('Edit Profil'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => context.read<AuthController>().logout(),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Keluar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _avatarRadius = 48.0;

class _ProfileAvatar extends StatefulWidget {
  const _ProfileAvatar({required this.imageUrl});

  final String? imageUrl;

  @override
  State<_ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<_ProfileAvatar> {
  bool _failedToLoad = false;

  @override
  void didUpdateWidget(covariant _ProfileAvatar oldWidget) {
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
      width: _avatarRadius * 2,
      height: _avatarRadius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: BaseColors.primary100,
        border: Border.all(color: BaseColors.primary200, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: _hasImage
          ? Image.network(
              widget.imageUrl!,
              fit: BoxFit.cover,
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
    );
  }

  Widget _placeholderIcon() {
    return Icon(Icons.person_rounded, size: _avatarRadius, color: BaseColors.primary700);
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: FontTheme.titleLarge),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: BaseColors.textSecondary)),
      ],
    );
  }
}
