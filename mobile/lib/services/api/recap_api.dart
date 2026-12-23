import 'package:bimbingan_online/core/network/api_client.dart';
import 'package:bimbingan_online/core/utils/json_utils.dart';
import 'package:bimbingan_online/models/recap_model.dart';

/// F13: rekap nilai.
class RecapApi {
  RecapApi(this._api);
  final ApiClient _api;

  Future<List<ClassGradeSummary>> mine() async {
    final res = await _api.get('/recap');
    return Json.list(res['data']).map(ClassGradeSummary.fromJson).toList();
  }

  Future<ClassRecap> ofClass(int classId) async {
    final res = await _api.get('/classes/$classId/recap');
    return ClassRecap.fromJson(Json.map(res['data']) ?? {});
  }

  Future<DownloadedPdf> pdf(int classId) async {
    final file = await _api.download('/classes/$classId/recap/pdf');
    return DownloadedPdf(file.bytes, file.fileName);
  }
}

class DownloadedPdf {
  const DownloadedPdf(this.bytes, this.fileName);
  final List<int> bytes;
  final String fileName;
}
