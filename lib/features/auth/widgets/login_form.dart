import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';
import 'package:tanampedia/features/auth/widgets/auth_text_field.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthController auth) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await auth.login(
      username: _usernameController.text.trim(),
      password: _passwordController.text,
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
            controller: _passwordController,
            label: 'Kata sandi',
            obscureText: true,
            errorText: auth.fieldErrors?['password']?.first,
            validator: (value) =>
                (value == null || value.isEmpty) ? 'Kata sandi wajib diisi.' : null,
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
                : const Text('Masuk'),
          ),
        ],
      ),
    );
  }
}
