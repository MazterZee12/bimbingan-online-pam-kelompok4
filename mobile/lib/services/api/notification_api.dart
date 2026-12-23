import 'package:bimbingan_online/core/network/api_client.dart';
import 'package:bimbingan_online/core/utils/json_utils.dart';
import 'package:bimbingan_online/models/notification_model.dart';

/// F15: inbox notifikasi dan token perangkat FCM.
class NotificationApi {
  NotificationApi(this._api);
  final ApiClient _api;

  Future<List<NotificationModel>> list({bool unreadOnly = false}) async {
    final res = await _api.get('/notifications', query: {'unread': unreadOnly ? 1 : null, 'limit': 100});
    return Json.list(res['data']).map(NotificationModel.fromJson).toList();
  }

  Future<int> unreadCount() async {
    final res = await _api.get('/notifications/unread-count');
    return Json.intOf(Json.map(res['data'])?['count']) ?? 0;
  }

  Future<void> markRead(int id) async {
    await _api.post('/notifications/$id/read');
  }

  Future<void> markAllRead() async {
    await _api.post('/notifications/read-all');
  }

  Future<void> registerToken(String token, String platform) async {
    await _api.post('/device-tokens', body: {'token': token, 'platform': platform});
  }

  Future<void> removeToken(String token) async {
    await _api.delete('/device-tokens', body: {'token': token});
  }
}
