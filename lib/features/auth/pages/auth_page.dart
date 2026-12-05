import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/themes/base_colors.dart';
import 'package:tanampedia/core/themes/font_theme.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';
import 'package:tanampedia/features/auth/widgets/login_form.dart';
import 'package:tanampedia/features/auth/widgets/register_form.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool _isLogin = true;

  void _toggleMode() {
    context.read<AuthController>().clearError();
    setState(() => _isLogin = !_isLogin);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              Text(
                'Tanampedia',
                textAlign: TextAlign.center,
                style: FontTheme.displayMedium.copyWith(color: BaseColors.primary700),
              ),
              const SizedBox(height: 8),
              Text(
                _isLogin ? 'Masuk ke akunmu' : 'Buat akun baru',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 32),
              _isLogin ? const LoginForm() : const RegisterForm(),
              const SizedBox(height: 16),
              TextButton(
                onPressed: _toggleMode,
                child: Text(_isLogin ? 'Belum punya akun? Daftar' : 'Sudah punya akun? Masuk'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
