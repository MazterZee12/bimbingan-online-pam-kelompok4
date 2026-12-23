import 'package:bimbingan_online/core/network/api_client.dart';
import 'package:bimbingan_online/core/utils/json_utils.dart';

class DashboardApi {
  DashboardApi(this._api);
  final ApiClient _api;

  /// Bentuk isi tergantung role, lihat docs/API_CONTRACT.md bagian Dashboard.
  Future<Map<String, dynamic>> get() async {
    final res = await _api.get('/dashboard');
    return Json.map(res['data']) ?? {};
  }
}
