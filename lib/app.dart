import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tanampedia/core/themes/app_theme.dart';
import 'package:tanampedia/core/widgets/web_phone_frame.dart';
import 'package:tanampedia/features/auth/state/auth_controller.dart';
import 'package:tanampedia/features/journal/state/journal_controller.dart';
import 'package:tanampedia/features/onboarding/state/onboarding_controller.dart';
import 'package:tanampedia/services/router_service.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final AuthController _authController;
  late final JournalController _journalController;
  late final OnboardingController _onboardingController;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authController = AuthController()..bootstrap();
    _onboardingController = OnboardingController()..bootstrap();
    _journalController = JournalController(
      tokenProvider: () => _authController.token,
    );
    _router = RouterService.createRouter(_authController, _onboardingController);
  }

  @override
  void dispose() {
    _authController.dispose();
    _onboardingController.dispose();
    _journalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _authController),
        ChangeNotifierProvider.value(value: _onboardingController),
        ChangeNotifierProvider.value(value: _journalController),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        builder: (context, child) => WebPhoneFrame(
          // ignore: deprecated_member_use
          child: MaterialUiCompatibilityBridge(child: child!),
        ),
        routerConfig: _router,
      ),
    );
  }
}
