import 'dart:async';
import 'dart:io';

import 'package:bimbingan_online/services/api/notification_api.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// F15: izin notifikasi, token perangkat, dan penerimaan pesan FCM.
class PushService {
  PushService(this._api);

  final NotificationApi _api;
  String? _token;
  final List<StreamSubscription<dynamic>> _subs = [];

  /// Dipanggil saat notifikasi diketuk. Isi map adalah field data dari backend.
  void Function(Map<String, dynamic> data)? onOpen;

  /// Dipanggil saat pesan masuk ketika aplikasi sedang terbuka.
  void Function(RemoteMessage message)? onForeground;

  String get _platform => Platform.isIOS ? 'ios' : 'android';

  Future<void> start() async {
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      _token = await messaging.getToken();
      if (_token != null) await _api.registerToken(_token!, _platform);

      _subs.add(messaging.onTokenRefresh.listen((token) {
        _token = token;
        _api.registerToken(token, _platform).catchError((_) {});
      }));
      _subs.add(FirebaseMessaging.onMessage.listen((m) => onForeground?.call(m)));
      _subs.add(FirebaseMessaging.onMessageOpenedApp.listen((m) => onOpen?.call(Map<String, dynamic>.from(m.data))));

      final initial = await messaging.getInitialMessage();
      if (initial != null) onOpen?.call(Map<String, dynamic>.from(initial.data));
    } catch (_) {
      // FCM belum dikonfigurasi atau izin ditolak. Login tidak boleh gagal karenanya.
    }
  }

  Future<void> stop() async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    try {
      final token = _token;
      if (token != null) await _api.removeToken(token);
      await FirebaseMessaging.instance.deleteToken();
    } catch (_) {
      // token sudah tidak berlaku, abaikan
    }
    _token = null;
  }
}
