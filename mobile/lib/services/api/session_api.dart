import 'package:bimbingan_online/core/network/api_client.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/json_utils.dart';
import 'package:bimbingan_online/models/session_model.dart';

/// F14: jadwal sesi bimbingan. Event Google Calendar dibuat di aplikasi, backend menyimpan jadwalnya.
class SessionApi {
  SessionApi(this._api);
  final ApiClient _api;

  Future<List<SessionModel>> list({bool upcoming = false}) async {
    final res = await _api.get('/sessions', query: {'upcoming': upcoming ? 1 : null});
    return Json.list(res['data']).map(SessionModel.fromJson).toList();
  }

  Future<List<SessionModel>> byClass(int classId) async {
    final res = await _api.get('/classes/$classId/sessions');
    return Json.list(res['data']).map(SessionModel.fromJson).toList();
  }

  Future<SessionModel> create(int classId, {required String title, String? description, required DateTime start, required DateTime end, String? meetLink, String? googleEventId}) async {
    final res = await _api.post('/classes/$classId/sessions', body: {
      'title': title,
      'description': description,
      'starts_at': Fmt.apiTime(start),
      'ends_at': Fmt.apiTime(end),
      'meet_link': meetLink,
      'google_event_id': googleEventId,
    });
    return SessionModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<SessionModel> update(int id, {required String title, String? description, required DateTime start, required DateTime end, String? meetLink}) async {
    final res = await _api.put('/sessions/$id', body: {
      'title': title,
      'description': description,
      'starts_at': Fmt.apiTime(start),
      'ends_at': Fmt.apiTime(end),
      'meet_link': meetLink,
    });
    return SessionModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<void> delete(int id) async {
    await _api.delete('/sessions/$id');
  }
}
