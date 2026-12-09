import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tanampedia/features/onboarding/pages/onboarding_page.dart';
import 'package:tanampedia/features/onboarding/state/onboarding_controller.dart';

Future<void> _pumpOnboarding(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  // Stops the looping illustration animation so pumpAndSettle can finish.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

  final controller = OnboardingController();
  await controller.bootstrap();

  final router = GoRouter(
    initialLocation: '/onboarding',
    routes: [
      GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingPage()),
      GoRoute(path: '/forum', builder: (context, state) => const Text('forum screen')),
    ],
  );

  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: controller,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

/// Mirrors the real app: the guide is pushed over a home page, and the router
/// refreshes whenever the onboarding controller notifies.
Future<void> _pumpReplayFromHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

  final controller = OnboardingController();
  await controller.bootstrap();

  final router = GoRouter(
    initialLocation: '/home',
    refreshListenable: controller,
    redirect: (context, state) {
      if (controller.status == OnboardingStatus.pending && state.matchedLocation != '/onboarding') {
        return '/onboarding';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/home',
        builder: (context, state) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => context.push('/onboarding?replay=1'),
              child: const Text('Buka panduan'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) =>
            OnboardingPage(replay: state.uri.queryParameters['replay'] == '1'),
      ),
      GoRoute(path: '/forum', builder: (context, state) => const Text('forum screen')),
    ],
  );

  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: controller,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _goToLastSlide(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('OnboardingPage', () {
    testWidgets('starts on the welcome slide with a skip button', (tester) async {
      await _pumpOnboarding(tester);

      expect(find.text('Selamat datang di Tanampedia'), findsOneWidget);
      expect(find.text('Lewati'), findsOneWidget);
      expect(find.text('1/4'), findsOneWidget);
    });

    testWidgets('skipping leaves the page and remembers not to show it again', (tester) async {
      await _pumpOnboarding(tester);

      await tester.tap(find.text('Lewati'));
      await tester.pumpAndSettle();

      expect(find.text('forum screen'), findsOneWidget);
      expect((await SharedPreferences.getInstance()).getBool('onboarding_hidden'), isTrue);
    });

    testWidgets('the last slide offers the "don\'t show again" switch', (tester) async {
      await _pumpOnboarding(tester);
      await _goToLastSlide(tester);

      expect(find.text('Tumbuh dan raih PediaPoint'), findsOneWidget);
      expect(find.text('Jangan tampilkan lagi'), findsOneWidget);
      expect(find.text('Mulai Berkebun'), findsOneWidget);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    });

    testWidgets('finishing a replay from the drawer closes it instead of restarting it', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'onboarding_hidden': true});
      await _pumpReplayFromHome(tester);

      await tester.tap(find.text('Buka panduan'));
      await tester.pumpAndSettle();
      expect(find.text('Selamat datang di Tanampedia'), findsOneWidget);

      await _goToLastSlide(tester);
      await tester.tap(find.text('Selesai'));
      await tester.pumpAndSettle();

      expect(find.text('Selamat datang di Tanampedia'), findsNothing);
      expect(find.text('Buka panduan'), findsOneWidget);
    });

    testWidgets('turning the switch off keeps the onboarding for next launch', (tester) async {
      await _pumpOnboarding(tester);
      await _goToLastSlide(tester);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);

      await tester.tap(find.text('Mulai Berkebun'));
      await tester.pumpAndSettle();

      expect(find.text('forum screen'), findsOneWidget);
      expect((await SharedPreferences.getInstance()).getBool('onboarding_hidden'), isFalse);
    });
  });
}
