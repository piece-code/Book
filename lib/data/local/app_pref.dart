import 'package:shared_preferences/shared_preferences.dart';

class AppPref {
  AppPref._(this._prefs);

  static AppPref? _instance;
  final SharedPreferences _prefs;

  static Future<void> init() async {
    _instance ??= AppPref._(await SharedPreferences.getInstance());
  }

  static AppPref getInstance() {
    return _instance!;
  }

  // USER ID
  String get currentUserId {
    return _prefs.getString(_userId) ?? '';
  }

  Future<void> setUserId(String id) async {
    await _prefs.setString(_userId, id);
  }

  static const _userId = 'user_id';
}
