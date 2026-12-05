import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/widgets/home_shell.dart';
import 'package:tanampedia/features/auth/pages/auth_page.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.watch<AuthController>().status;

    return switch (status) {
      AuthStatus.unknown => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      AuthStatus.unauthenticated => const AuthPage(),
      AuthStatus.authenticated => const HomeShell(),
    };
  }
}
