import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferenceHelper {
  SharedPreferenceHelper._();

  static const String _hasSeenOnboardingKey = 'has_seen_onboarding';
  static const String _autoSaveScansKey = 'auto_save_scans';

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

  static bool getAutoSaveScans() {
    return _prefs?.getBool(_autoSaveScansKey) ?? true;
  }

  static Future<bool> setAutoSaveScans(bool enabled) async {
    final SharedPreferences? prefs = _prefs;
    if (prefs == null) return false;
    return prefs.setBool(_autoSaveScansKey, enabled);
  }
}
