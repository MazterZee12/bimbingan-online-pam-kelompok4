import 'package:bimbingan_online/services/api/notification_api.dart';
import 'package:flutter/foundation.dart';

/// Jumlah notifikasi belum dibaca untuk lencana di ikon lonceng.
class NotificationProvider extends ChangeNotifier {
  NotificationProvider(this._api);

  final NotificationApi _api;
  int unread = 0;

  Future<void> refreshUnread() async {
    try {
      unread = await _api.unreadCount();
      notifyListeners();
    } catch (_) {
      // gagal sementara (offline), biarkan angka lama
    }
  }

  void clear() {
    unread = 0;
    notifyListeners();
  }
}
