import 'package:material_ui/material_ui.dart';
import 'package:tanampedia/core/themes/app_theme.dart';
import 'package:tanampedia/core/widgets/home_shell.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // ignore: deprecated_member_use
      builder: (context, child) => MaterialUiCompatibilityBridge(child: child!),
      home: const HomeShell(),
    );
  }
}
