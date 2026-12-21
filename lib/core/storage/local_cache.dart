import 'dart:convert';

import 'package:get/get.dart';

import 'session_store.dart';

/// Small JSON cache layered on the persistent [SessionStore].
///
/// Cached keys are seeded by controllers for immediate rendering after an app
/// restart and then refreshed from the API.
abstract final class LocalCache {
  static SessionStore? get _store {
    if (!Get.isRegistered<SessionStore>()) return null;
    return Get.find<SessionStore>();
  }

  static Future<Map<String, dynamic>?> readMap(String key) async {
    final raw = await _readRaw(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } on Object {
      // Ignore corrupted cache entries and let the API refill them.
    }
    return null;
  }

  static Future<List<dynamic>?> readList(String key) async {
    final raw = await _readRaw(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded;
    } on Object {
      // Ignore corrupted cache entries and let the API refill them.
    }
    return null;
  }

  // Keep a single cache entry modest so large inline media payloads do not
  // bloat platform preferences. Oversized entries are left to the API refresh.
  static const _maxEntryLength = 512 * 1024;

  static Future<void> write(String key, Object? value) async {
    final store = _store;
    if (store == null || value == null) return;
    try {
      final encoded = jsonEncode(value);
      if (encoded.length > _maxEntryLength) return;
      await store.writeCache(key, encoded);
    } on Object {
      // Cache writes are best-effort.
    }
  }

  static Future<void> remove(String key) async {
    final store = _store;
    if (store == null) return;
    try {
      await store.removeCache(key);
    } on Object {
      // Cache removals are best-effort.
    }
  }

  static Future<String?> _readRaw(String key) async {
    final store = _store;
    if (store == null) return null;
    try {
      return await store.readCache(key);
    } on Object {
      return null;
    }
  }
}
