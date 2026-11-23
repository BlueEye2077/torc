import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferenceHelper {
  SharedPreferenceHelper._();

  static const String _hasSeenOnboardingKey = 'has_seen_onboarding';

  static SharedPreferences? _prefs;

  static Future<void> prefsInit() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<void> saveSeenOnBoarding() async {
    await _prefs?.setBool(_hasSeenOnboardingKey, true);
  }

  static bool getSeenOnBoarding() {
    return _prefs?.getBool(_hasSeenOnboardingKey) ?? false;
  }
}
