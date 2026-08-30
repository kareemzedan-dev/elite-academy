import 'package:shared_preferences/shared_preferences.dart';

/// Persists the access token used for `Authorization: Bearer <token>`.
class TokenStorage {
  TokenStorage();

  static const String _tokenKey = 'access_token';
  static const String _isGuestKey = 'is_guest_session';

  String? _token;
  bool _isGuest = false;

  String? get token => _token;
  bool get hasToken => _token != null && _token!.isNotEmpty;
  bool get isGuest => _isGuest;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    _isGuest = prefs.getBool(_isGuestKey) ?? false;
  }

  Future<void> saveToken(String token, {bool isGuest = false}) async {
    _token = token;
    _isGuest = isGuest;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setBool(_isGuestKey, isGuest);
  }

  Future<void> clear() async {
    _token = null;
    _isGuest = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_isGuestKey);
  }
}
