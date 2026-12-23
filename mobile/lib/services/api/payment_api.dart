import 'package:bimbingan_online/core/network/api_client.dart';
import 'package:bimbingan_online/core/utils/json_utils.dart';
import 'package:bimbingan_online/models/payment_model.dart';

/// F05: verifikasi pembayaran (admin) dan riwayat pembayaran (siswa).
class PaymentApi {
  PaymentApi(this._api);
  final ApiClient _api;

  Future<List<PaymentModel>> all({String? status}) async {
    final res = await _api.get('/admin/payments', query: {'status': status});
    return Json.list(res['data']).map(PaymentModel.fromJson).toList();
  }

  Future<PaymentModel> show(int id) async {
    final res = await _api.get('/admin/payments/$id');
    return PaymentModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<List<PaymentModel>> mine() async {
    final res = await _api.get('/payments');
    return Json.list(res['data']).map(PaymentModel.fromJson).toList();
  }

  Future<void> approve(int id, {String? note}) async {
    await _api.post('/admin/payments/$id/approve', body: {'note': note});
  }

  Future<void> reject(int id, String note) async {
    await _api.post('/admin/payments/$id/reject', body: {'note': note});
  }
}
