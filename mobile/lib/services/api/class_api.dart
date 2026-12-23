import 'package:bimbingan_online/core/network/api_client.dart';
import 'package:bimbingan_online/core/utils/json_utils.dart';
import 'package:bimbingan_online/models/class_model.dart';
import 'package:bimbingan_online/models/user_model.dart';

/// F03 (kelola kelas, admin) dan F04 (katalog kelas, siswa).
class ClassApi {
  ClassApi(this._api);
  final ApiClient _api;

  Future<List<ClassModel>> list({String? q, String? level, bool mine = false}) async {
    final res = await _api.get('/classes', query: {'q': q, 'level': level, 'mine': mine ? 1 : null});
    return Json.list(res['data']).map(ClassModel.fromJson).toList();
  }

  Future<ClassModel> show(int id) async {
    final res = await _api.get('/classes/$id');
    return ClassModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<List<UserModel>> students(int classId) async {
    final res = await _api.get('/classes/$classId/students');
    return Json.list(res['data']).map(UserModel.fromJson).toList();
  }

  Future<ClassModel> create(Map<String, dynamic> body) async {
    final res = await _api.post('/admin/classes', body: body);
    return ClassModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<ClassModel> update(int id, Map<String, dynamic> body) async {
    final res = await _api.put('/admin/classes/$id', body: body);
    return ClassModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<void> delete(int id) async {
    await _api.delete('/admin/classes/$id');
  }
}
