import 'package:shared_preferences/shared_preferences.dart';

/// Stores local auth preferences (remember me + saved email).
/// Supabase itself stores the session token when remember me is enabled.
class AuthPreferences {
  AuthPreferences({SharedPreferences? preferences})
      : _preferences = preferences;

  static const _rememberMeKey = 'remember_me';
  static const _savedEmailKey = 'saved_email';

  SharedPreferences? _preferences;

  Future<SharedPreferences> get _prefs async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  /// Whether user wants to stay logged in after closing the app.
  Future<bool> getRememberMe() async {
    final prefs = await _prefs;
    return prefs.getBool(_rememberMeKey) ?? false;
  }

  Future<void> setRememberMe(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_rememberMeKey, value);
  }

  /// Email prefilled on login screen when remember me was used before.
  Future<String?> getSavedEmail() async {
    final prefs = await _prefs;
    return prefs.getString(_savedEmailKey);
  }

  Future<void> setSavedEmail(String email) async {
    final prefs = await _prefs;
    await prefs.setString(_savedEmailKey, email.trim());
  }

  Future<void> clearSavedEmail() async {
    final prefs = await _prefs;
    await prefs.remove(_savedEmailKey);
  }
}
