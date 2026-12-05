import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';
import 'package:tanampedia/features/auth/widgets/auth_text_field.dart';

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _password1Controller = TextEditingController();
  final _password2Controller = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _displayNameController.dispose();
    _password1Controller.dispose();
    _password2Controller.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthController auth) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await auth.register(
      username: _usernameController.text.trim(),
      displayName: _displayNameController.text.trim(),
      password1: _password1Controller.text,
      password2: _password2Controller.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthTextField(
            controller: _usernameController,
            label: 'Username',
            errorText: auth.fieldErrors?['username']?.first,
            validator: (value) =>
                (value == null || value.trim().isEmpty) ? 'Username wajib diisi.' : null,
          ),
          const SizedBox(height: 16),
          AuthTextField(
            controller: _displayNameController,
            label: 'Nama tampilan',
            errorText: auth.fieldErrors?['display_name']?.first,
            validator: (value) =>
                (value == null || value.trim().isEmpty) ? 'Nama tampilan wajib diisi.' : null,
          ),
          const SizedBox(height: 16),
          AuthTextField(
            controller: _password1Controller,
            label: 'Kata sandi',
            obscureText: true,
            errorText: auth.fieldErrors?['password1']?.first,
            validator: (value) =>
                (value == null || value.isEmpty) ? 'Kata sandi wajib diisi.' : null,
          ),
          const SizedBox(height: 16),
          AuthTextField(
            controller: _password2Controller,
            label: 'Ulangi kata sandi',
            obscureText: true,
            errorText: auth.fieldErrors?['password2']?.first,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Konfirmasi kata sandi wajib diisi.';
              }
              if (value != _password1Controller.text) {
                return 'Kata sandi tidak cocok.';
              }
              return null;
            },
          ),
          if (auth.errorMessage.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(auth.errorMessage, style: const TextStyle(color: BaseColors.error)),
          ],
          const SizedBox(height: 24),
          FilledButton(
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
                : const Text('Daftar'),
          ),
        ],
      ),
    );
  }
}
