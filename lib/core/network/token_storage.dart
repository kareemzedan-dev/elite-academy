import 'package:shared_preferences/shared_preferences.dart';

/// Persists the access token used for `Authorization: Bearer <token>`.
class TokenStorage {
  TokenStorage();

  static const String _tokenKey = 'access_token';
  static const String _isGuestKey = 'is_guest_session';
  static const String _roleKey = 'user_role';
  static const String _deviceIdKey = 'device_id';
  static const String _rememberedEmailKey = 'remembered_email';

  String? _token;
  bool _isGuest = false;
  String? _role;
  String? _deviceId;

  /// Bumped on [saveToken] / [clear] so an in-flight [load] cannot clobber
  /// a newer in-memory session with a stale SharedPreferences snapshot.
  int _epoch = 0;

  String? get token => _token;
  bool get hasToken => _token != null && _token!.isNotEmpty;
  bool get isGuest => _isGuest;
  String get role => (_role ?? 'student').trim().toLowerCase();
  String? get deviceId => _deviceId;

  Future<void> load() async {
    final epoch = _epoch;
    final prefs = await SharedPreferences.getInstance();
    if (epoch != _epoch) return;
    _token = prefs.getString(_tokenKey);
    _isGuest = prefs.getBool(_isGuestKey) ?? false;
    _role = prefs.getString(_roleKey);
    _deviceId = prefs.getString(_deviceIdKey);
  }

  Future<void> saveToken(String token, {bool isGuest = false}) async {
    _epoch++;
    final epoch = _epoch;
    _token = token;
    _isGuest = isGuest;
    final prefs = await SharedPreferences.getInstance();
    if (epoch != _epoch) return;
    await prefs.setString(_tokenKey, token);
    await prefs.setBool(_isGuestKey, isGuest);
  }

  Future<void> saveRole(String? role) async {
    _role = role?.trim().toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    if (_role == null || _role!.isEmpty) {
      await prefs.remove(_roleKey);
    } else {
      await prefs.setString(_roleKey, _role!);
    }
  }

  Future<String> ensureDeviceId() async {
    if (_deviceId != null && _deviceId!.isNotEmpty) return _deviceId!;
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(_deviceIdKey);
    if (existing != null && existing.isNotEmpty) {
      _deviceId = existing;
      return existing;
    }
    final created = DateTime.now().microsecondsSinceEpoch.toString();
    _deviceId = created;
    await prefs.setString(_deviceIdKey, created);
    return created;
  }

  Future<void> clear() async {
    _epoch++;
    final epoch = _epoch;
    _token = null;
    _isGuest = false;
    _role = null;
    final prefs = await SharedPreferences.getInstance();
    if (epoch != _epoch) return;
    await prefs.remove(_tokenKey);
    await prefs.remove(_isGuestKey);
    await prefs.remove(_roleKey);
  }

  Future<void> saveRememberedEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_rememberedEmailKey, email.trim());
  }

  Future<void> clearRememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_rememberedEmailKey);
  }

  Future<String?> rememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_rememberedEmailKey)?.trim() ?? '';
    return value.isEmpty ? null : value;
  }
}
