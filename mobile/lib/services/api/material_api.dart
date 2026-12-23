import 'package:bimbingan_online/core/network/api_client.dart';
import 'package:bimbingan_online/core/utils/json_utils.dart';
import 'package:bimbingan_online/models/material_model.dart';

/// F06 (kelola materi, tutor) dan F07 (daftar dan unduh materi, siswa).
class MaterialApi {
  MaterialApi(this._api);
  final ApiClient _api;

  Future<List<MaterialModel>> list(int classId) async {
    final res = await _api.get('/classes/$classId/materials');
    return Json.list(res['data']).map(MaterialModel.fromJson).toList();
  }

  Future<MaterialModel> create(int classId, {required String title, String? description, int? meetingNo, String? videoUrl, String? filePath}) async {
    final res = await _api.multipart(
      '/classes/$classId/materials',
      fields: _fields(title, description, meetingNo, videoUrl),
      files: {if (filePath != null) 'file': filePath},
    );
    return MaterialModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<MaterialModel> update(int id, {required String title, String? description, int? meetingNo, String? videoUrl, String? filePath}) async {
    final res = await _api.multipart(
      '/materials/$id',
      fields: _fields(title, description, meetingNo, videoUrl),
      files: {if (filePath != null) 'file': filePath},
    );
    return MaterialModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<void> delete(int id) async {
    await _api.delete('/materials/$id');
  }

  Map<String, String> _fields(String title, String? description, int? meetingNo, String? videoUrl) => {
        'title': title,
        if (description != null && description.isNotEmpty) 'description': description,
        if (meetingNo != null) 'meeting_no': '$meetingNo',
        if (videoUrl != null && videoUrl.isNotEmpty) 'video_url': videoUrl,
      };
}
