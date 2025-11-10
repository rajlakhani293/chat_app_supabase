import 'package:shared_preferences/shared_preferences.dart';

class AppPreference {
  // Singleton pattern
  static final AppPreference _instance = AppPreference._internal();

  factory AppPreference() => _instance;

  AppPreference._internal();

  SharedPreferences? _prefs;

  /// Initialize SharedPreferences (call this in `main()` before runApp)
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Keys
  static const String userData = 'userData';
  static const String fcmToken = 'fcmToken';
  static const String isLogin = 'isLogin';
  static const String authToken = 'authToken';

  // Setters
  Future<void> setIsLogin(bool value) async {
    await _prefs?.setBool(isLogin, value);
  }

  Future<void> setFcmToken(String token) async {
    await _prefs?.setString(fcmToken, token);
  }

  Future<void> setAuthToken(String token) async {
    await _prefs?.setString(authToken, token);
  }

  // Future<void> saveUser(UserData user) async {
  //   final jsonString = jsonEncode(user.toJson());
  //   await _prefs?.setString(userData, jsonString);
  // }

  // UserData? getUser() {
  //   final jsonString = _prefs?.getString(userData);
  //   if (jsonString == null) return null;
  //
  //   final jsonMap = jsonDecode(jsonString);
  //   return UserData.fromJson(jsonMap);
  // }

  // Getters
  bool get getIsLogin => _prefs?.getBool(isLogin) ?? false;

  String get getFcmToken => _prefs?.getString(fcmToken) ?? '';

  String get getAuthToken => _prefs?.getString(authToken) ?? '';


  // Clear all preferences
  Future<void> clearAll() async {
    await _prefs?.clear();
  }
}
