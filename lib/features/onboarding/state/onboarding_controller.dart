import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [pending]: the onboarding must be shown before anything else.
/// [done]: it has been shown (or is switched off) for this app session.
enum OnboardingStatus { unknown, pending, done }

class OnboardingController extends ChangeNotifier {
  OnboardingController({Future<SharedPreferences> Function()? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance;

  static const _hiddenKey = 'onboarding_hidden';

  final Future<SharedPreferences> Function() _preferences;

  OnboardingStatus status = OnboardingStatus.unknown;

  /// What the "Jangan tampilkan lagi" switch starts at. On a first launch it
  /// is on, so the onboarding only appears once unless the user turns it off.
  bool hideNextLaunch = true;

  Future<void> bootstrap() async {
    try {
      final prefs = await _preferences();
      final stored = prefs.getBool(_hiddenKey);
      hideNextLaunch = stored ?? true;
      status = stored == true ? OnboardingStatus.done : OnboardingStatus.pending;
    } catch (_) {
      // Broken storage must never trap the user behind the onboarding.
      status = OnboardingStatus.done;
    }
    notifyListeners();
  }

  /// Marks the onboarding as finished for this session and remembers whether
  /// it should be skipped on later launches.
  Future<void> complete({required bool dontShowAgain}) async {
    final statusChanged = status != OnboardingStatus.done;
    hideNextLaunch = dontShowAgain;
    status = OnboardingStatus.done;

    // The router refreshes on every notification, and a refresh rebuilds a
    // guide that was pushed on top of another page (the drawer's "Panduan")
    // from its first slide. Only the first launch actually changes status.
    if (statusChanged) notifyListeners();

    try {
      final prefs = await _preferences();
      await prefs.setBool(_hiddenKey, dontShowAgain);
    } catch (_) {
      // Not being able to remember the choice is harmless.
    }
  }
}
