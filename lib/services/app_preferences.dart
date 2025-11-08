import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static const String _isFirstInstallKey = 'is_first_install';
  static const String _selectedLanguageKey = 'selected_language';
  static const String _selectedCountryKey = 'selected_country';
  static const String _themeModeKey = 'theme_mode';

  // Check if it's first install
  static Future<bool> isFirstInstall() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isFirstInstallKey) ?? true;
  }

  // Mark app as installed
  static Future<void> setAppInstalled() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isFirstInstallKey, false);
  }

  // Language selection
  static Future<void> setLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedLanguageKey, language);
  }

  static Future<String?> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedLanguageKey);
  }

  // Country selection
  static Future<void> setCountry(String country) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedCountryKey, country);
  }

  static Future<String?> getCountry() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedCountryKey);
  }

  // Theme mode (0 = light, 1 = dark, 2 = system)
  static Future<void> setThemeMode(int mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeModeKey, mode);
  }

  static Future<int> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_themeModeKey) ?? 0;
  }
}

