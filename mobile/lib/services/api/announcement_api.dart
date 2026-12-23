import 'package:bimbingan_online/core/network/api_client.dart';
import 'package:bimbingan_online/core/utils/json_utils.dart';
import 'package:bimbingan_online/models/announcement_model.dart';

/// F11 (kelola) dan F12 (lihat) pengumuman.
class AnnouncementApi {
  AnnouncementApi(this._api);
  final ApiClient _api;

  Future<List<AnnouncementModel>> list({int? classId}) async {
    final res = await _api.get('/announcements', query: {'class_id': classId});
    return Json.list(res['data']).map(AnnouncementModel.fromJson).toList();
  }

  Future<AnnouncementModel> show(int id) async {
    final res = await _api.get('/announcements/$id');
    return AnnouncementModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<AnnouncementModel> create({required String title, required String body, int? classId}) async {
    final res = await _api.post('/announcements', body: {'title': title, 'body': body, if (classId != null) 'class_id': classId});
    return AnnouncementModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<AnnouncementModel> update(int id, {required String title, required String body}) async {
    final res = await _api.put('/announcements/$id', body: {'title': title, 'body': body});
    return AnnouncementModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<void> delete(int id) async {
    await _api.delete('/announcements/$id');
  }
}
