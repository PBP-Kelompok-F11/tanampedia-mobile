import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:url_launcher/url_launcher.dart';

abstract final class ArLauncher {
  /// Opens the standalone AR page outside the app. On Android this targets
  /// Chrome, whose WebXR runs AR itself. The intent plugin falls back to the
  /// default browser when Chrome is not installed.
  static Future<bool> open(Uri url) async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        await AndroidIntent(
          action: 'action_view',
          data: url.toString(),
          package: 'com.android.chrome',
        ).launch();
        return true;
      } on Object {
        // Fall through to url_launcher below.
      }
    }

    try {
      return await launchUrl(url, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  }
}
