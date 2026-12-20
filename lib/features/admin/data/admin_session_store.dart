import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/admin_session.dart';

class AdminSessionStore {
  static const String cacheKey = 'admin_session_cache_v1';

  static Future<bool> save(AdminSession session) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(session.toJson());
      return await prefs.setString(cacheKey, encoded);
    } catch (_) {
      return false;
    }
  }

  static Future<AdminSession?> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = prefs.getString(cacheKey);
      if (encoded == null || encoded.isEmpty) return null;

      final session = AdminSession.tryParse(encoded);
      if (session == null) {
        await prefs.remove(cacheKey);
      }
      return session;
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(cacheKey);
    } catch (_) {}
  }
}
