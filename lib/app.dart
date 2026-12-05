import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/themes/app_theme.dart';
import 'package:tanampedia/core/widgets/auth_gate.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthController()..bootstrap(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        // ignore: deprecated_member_use
        builder: (context, child) => MaterialUiCompatibilityBridge(child: child!),
        home: const AuthGate(),
      ),
    );
  }
}
