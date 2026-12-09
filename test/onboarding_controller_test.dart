import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tanampedia/features/onboarding/state/onboarding_controller.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('OnboardingController', () {
    test('a first launch is pending and the switch starts on', () async {
      final controller = OnboardingController();
      await controller.bootstrap();

      expect(controller.status, OnboardingStatus.pending);
      expect(controller.hideNextLaunch, isTrue);
    });

    test('finishing with "don\'t show again" skips it on later launches', () async {
      final first = OnboardingController();
      await first.bootstrap();
      await first.complete(dontShowAgain: true);

      expect(first.status, OnboardingStatus.done);

      final second = OnboardingController();
      await second.bootstrap();
      expect(second.status, OnboardingStatus.done);
      expect(second.hideNextLaunch, isTrue);
    });

    test('finishing with the switch off shows it again next launch only', () async {
      final first = OnboardingController();
      await first.bootstrap();
      await first.complete(dontShowAgain: false);

      // Not shown again within the same session...
      expect(first.status, OnboardingStatus.done);

      // ...but it comes back on the next launch.
      final second = OnboardingController();
      await second.bootstrap();
      expect(second.status, OnboardingStatus.pending);
      expect(second.hideNextLaunch, isFalse);
    });

    test('notifies listeners when the status changes', () async {
      final controller = OnboardingController();
      var notifications = 0;
      controller.addListener(() => notifications++);

      await controller.bootstrap();
      await controller.complete(dontShowAgain: true);

      expect(notifications, 2);
    });

    test('finishing again once it is done does not notify listeners', () async {
      SharedPreferences.setMockInitialValues({'onboarding_hidden': true});
      final controller = OnboardingController();
      await controller.bootstrap();
      expect(controller.status, OnboardingStatus.done);

      var notifications = 0;
      controller.addListener(() => notifications++);

      // This is what the drawer's "Panduan" does when the user presses Selesai.
      await controller.complete(dontShowAgain: false);

      expect(notifications, 0);
      expect(controller.hideNextLaunch, isFalse);
      expect((await SharedPreferences.getInstance()).getBool('onboarding_hidden'), isFalse);
    });

    test('broken storage never traps the user in the onboarding', () async {
      final controller = OnboardingController(
        preferences: () => Future.error(StateError('storage unavailable')),
      );

      await controller.bootstrap();
      expect(controller.status, OnboardingStatus.done);

      await controller.complete(dontShowAgain: true);
      expect(controller.status, OnboardingStatus.done);
    });
  });
}
