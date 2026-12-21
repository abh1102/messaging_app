import 'package:shared_preferences/shared_preferences.dart';

/// Persistent storage for the signed-in session and cached API data.
///
/// The token is kept separately from cached content so logging out can remove
/// both without touching unrelated preferences.
abstract class SessionStore {
  Future<String?> readToken();
  Future<void> writeToken(String token);
  Future<void> removeToken();

  Future<String?> readCache(String key);
  Future<void> writeCache(String key, String value);
  Future<void> removeCache(String key);

  Future<void> clearCache();
  Future<void> clear();
}

class SharedPreferencesSessionStore implements SessionStore {
  SharedPreferencesSessionStore([this._preferences]);

  static const _tokenKey = 'saanbit.auth.token';
  static const _cachePrefix = 'saanbit.cache.';

  SharedPreferencesAsync? _preferences;

  SharedPreferencesAsync? _instance() {
    if (_preferences != null) return _preferences;
    try {
      _preferences = SharedPreferencesAsync();
    } on Object {
      // Widget tests and unsupported platforms may not register the plugin.
      return null;
    }
    return _preferences;
  }

  @override
  Future<String?> readToken() async {
    final preferences = _instance();
    if (preferences == null) return null;
    try {
      final value = await preferences.getString(_tokenKey);
      final trimmed = value?.trim();
      return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    } on Object {
      // Storage failures must not prevent the app from opening.
      return null;
    }
  }

  @override
  Future<void> writeToken(String token) async {
    final preferences = _instance();
    if (preferences == null) return;
    try {
      await preferences.setString(_tokenKey, token.trim());
    } on Object {
      // Keep the in-memory session usable even if persistence fails.
    }
  }

  @override
  Future<void> removeToken() async {
    final preferences = _instance();
    if (preferences == null) return;
    try {
      await preferences.remove(_tokenKey);
    } on Object {
      // Ignore storage plugin failures.
    }
  }

  @override
  Future<String?> readCache(String key) async {
    final preferences = _instance();
    if (preferences == null) return null;
    try {
      return await preferences.getString('$_cachePrefix$key');
    } on Object {
      return null;
    }
  }

  @override
  Future<void> writeCache(String key, String value) async {
    final preferences = _instance();
    if (preferences == null) return;
    try {
      await preferences.setString('$_cachePrefix$key', value);
    } on Object {
      // Cache writes are best-effort.
    }
  }

  @override
  Future<void> removeCache(String key) async {
    final preferences = _instance();
    if (preferences == null) return;
    try {
      await preferences.remove('$_cachePrefix$key');
    } on Object {
      // Cache removals are best-effort.
    }
  }

  @override
  Future<void> clearCache() async {
    final preferences = _instance();
    if (preferences == null) return;
    try {
      final keys = await preferences.getKeys();
      for (final key in keys.where((key) => key.startsWith(_cachePrefix))) {
        await preferences.remove(key);
      }
    } on Object {
      // Cache clearing is best-effort.
    }
  }

  @override
  Future<void> clear() async {
    await removeToken();
    await clearCache();
  }
}

/// In-memory store used by tests and as a fallback where persistence is
/// unavailable. It mirrors the persistence contract of the platform store.
class MemorySessionStore implements SessionStore {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<String?> readToken() async {
    final value = _values['token']?.trim();
    return (value == null || value.isEmpty) ? null : value;
  }

  @override
  Future<void> writeToken(String token) async {
    _values['token'] = token.trim();
  }

  @override
  Future<void> removeToken() async {
    _values.remove('token');
  }

  @override
  Future<String?> readCache(String key) async => _values['cache.$key'];

  @override
  Future<void> writeCache(String key, String value) async {
    _values['cache.$key'] = value;
  }

  @override
  Future<void> removeCache(String key) async {
    _values.remove('cache.$key');
  }

  @override
  Future<void> clearCache() async {
    _values.removeWhere((key, _) => key.startsWith('cache.'));
  }

  @override
  Future<void> clear() async {
    _values.clear();
  }
}
