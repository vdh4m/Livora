import 'package:shared_preferences/shared_preferences.dart';

class FirstLaunchService {
  FirstLaunchService._();

  static const _key = 'livora_has_seen_onboarding';

  /// Returns true if the user has NEVER seen onboarding before.
  static Future<bool> isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeen = prefs.getBool(_key) ?? false;
    return !hasSeen;
  }

  /// Call this after onboarding finishes so we never show it again.
  static Future<void> markOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }

  /// Debug helper — resets onboarding flag (use in dev only).
  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
