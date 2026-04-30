import 'package:shared_preferences/shared_preferences.dart';

/// Regular key-value storage
class LocalStorage {
  final SharedPreferences _prefs;
  const LocalStorage(this._prefs);

  Future<void> setString(String key, String value) async =>
      _prefs.setString(key, value);
  String? getString(String key) => _prefs.getString(key);
  Future<void> setBool(String key, bool value) async =>
      _prefs.setBool(key, value);
  bool? getBool(String key) => _prefs.getBool(key);
  Future<void> remove(String key) async => _prefs.remove(key);
  Future<void> clear() async => _prefs.clear();
}

/// Secure storage — uses SharedPreferences as web-compatible fallback
/// Replace with flutter_secure_storage on mobile builds
class SecureStorage {
  final SharedPreferences _prefs;
  const SecureStorage(this._prefs);

  Future<void> write(String key, String value) async =>
      _prefs.setString('secure_$key', value);
  Future<String?> read(String key) async =>
      _prefs.getString('secure_$key');
  Future<void> delete(String key) async =>
      _prefs.remove('secure_$key');
  Future<void> deleteAll() async {
    final keys = _prefs.getKeys()
        .where((k) => k.startsWith('secure_'))
        .toList();
    for (final k in keys) {
      await _prefs.remove(k);
    }
  }
}

class StorageKeys {
  static const String authToken = 'auth_token';
  static const String userId = 'user_id';
  static const String userName = 'user_name';
  static const String userEmail = 'user_email';
  static const String onboardingDone = 'onboarding_done';
  static const String currentSemester = 'current_semester';
}
