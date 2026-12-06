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
      backgroundColor: BaseColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset('assets/icons/tanampedia-logo.png', height: 56),
                  const SizedBox(height: 20),
                  Text(
                    _isLogin ? 'Selamat datang kembali' : 'Buat akun baru',
                    textAlign: TextAlign.center,
                    style: FontTheme.headlineMedium.copyWith(color: BaseColors.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isLogin
                        ? 'Masuk untuk lanjut berkebun bersama Tanampedia.'
                        : 'Daftar untuk mulai mengumpulkan PediaPoint.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: BaseColors.textSecondary),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: BaseColors.raised,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: BaseColors.black10,
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: _isLogin ? const LoginForm() : const RegisterForm(),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isLogin ? 'Belum punya akun?' : 'Sudah punya akun?',
                        style: const TextStyle(color: BaseColors.textSecondary),
                      ),
                      TextButton(
                        onPressed: _toggleMode,
                        child: Text(_isLogin ? 'Daftar' : 'Masuk'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
