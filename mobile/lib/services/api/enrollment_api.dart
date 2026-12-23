import 'package:bimbingan_online/core/network/api_client.dart';
import 'package:bimbingan_online/core/utils/json_utils.dart';
import 'package:bimbingan_online/models/enrollment_model.dart';
import 'package:bimbingan_online/models/payment_model.dart';

/// F04: pendaftaran kelas dan unggah bukti transfer (siswa).
class EnrollmentApi {
  EnrollmentApi(this._api);
  final ApiClient _api;

  Future<List<EnrollmentModel>> mine() async {
    final res = await _api.get('/enrollments');
    return Json.list(res['data']).map(EnrollmentModel.fromJson).toList();
  }

  Future<EnrollmentModel> show(int id) async {
    final res = await _api.get('/enrollments/$id');
    return EnrollmentModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<EnrollmentModel> enroll(int classId) async {
    final res = await _api.post('/classes/$classId/enroll');
    return EnrollmentModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<PaymentModel> uploadProof({
    required int enrollmentId,
    required String bankName,
    required String senderName,
    required double amount,
    required String proofPath,
  }) async {
    final res = await _api.multipart(
      '/enrollments/$enrollmentId/payment',
      fields: {'bank_name': bankName, 'sender_name': senderName, 'amount': amount.round().toString()},
      files: {'proof': proofPath},
    );
    return PaymentModel.fromJson(Json.map(res['data']) ?? {});
  }
}
