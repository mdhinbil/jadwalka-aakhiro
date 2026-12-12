import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The app's name in each language: in the app, on the web tab, and (on
/// Android) under the icon on the home screen.
String appNameIn(String lang) => switch (lang) {
      'en' => 'Akhirah Schedule',
      'ar' => 'جدول الآخرة',
      _ => 'Jadwalka Aakhiro',
    };

const _channel = MethodChannel('jadwalka/launcher');

/// Switch the Android home-screen name to [lang]. Anywhere else, or if the
/// native side is missing, nothing happens - a name is never worth a crash.
Future<void> setLauncherName(String lang) async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  try {
    await _channel.invokeMethod('setName', {'lang': lang});
  } catch (_) {}
}
