import 'dart:convert';

import 'package:bimbingan_online/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan data pengguna terakhir secara lokal. Token tidak disimpan di sini,
/// Firebase menyimpan sesi dan memperbarui ID token sendiri.
class SessionStore {
  SessionStore(this._prefs);

  final SharedPreferences _prefs;
  static const _userKey = 'session_user';

  UserModel? loadUser() {
    final raw = _prefs.getString(_userKey);
    if (raw == null) return null;
    try {
      return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUser(UserModel user) => _prefs.setString(_userKey, jsonEncode(user.toJson()));

  Future<void> clear() => _prefs.remove(_userKey);
}
