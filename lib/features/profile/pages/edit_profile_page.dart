import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/widgets/app_error_banner.dart';
import 'package:tanampedia/core/widgets/app_text_field.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _displayNameController;
  late final TextEditingController _bioController;
  late final TextEditingController _photoUrlController;

  @override
  void initState() {
    super.initState();
    final profile = context.read<AuthController>().profile;
    _displayNameController = TextEditingController(text: profile?.displayName ?? '');
    _bioController = TextEditingController(text: profile?.bio ?? '');
    _photoUrlController = TextEditingController(text: profile?.profilePictureUrl ?? '');
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _bioController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthController auth) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final success = await auth.updateProfile(
      displayName: _displayNameController.text.trim(),
      bio: _bioController.text.trim(),
      profilePictureUrl: _photoUrlController.text.trim(),
    );
    if (success && mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _displayNameController,
                  label: 'Nama tampilan',
                  prefixIcon: Icons.badge_outlined,
                  errorText: auth.fieldErrors?['display_name']?.first,
                  validator: (value) =>
                      (value == null || value.trim().isEmpty)
                      ? 'Nama tampilan wajib diisi.'
                      : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _bioController,
                  label: 'Bio',
                  prefixIcon: Icons.info_outline_rounded,
                  maxLines: 3,
                  errorText: auth.fieldErrors?['bio']?.first,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _photoUrlController,
                  label: 'URL foto profil',
                  prefixIcon: Icons.image_outlined,
                  keyboardType: TextInputType.url,
                  errorText: auth.fieldErrors?['profile_picture_url']?.first,
                ),
                if (auth.errorMessage.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  AppErrorBanner(message: auth.errorMessage),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: auth.isSubmitting ? null : () => _submit(auth),
                  child: auth.isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: BaseColors.white100,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
