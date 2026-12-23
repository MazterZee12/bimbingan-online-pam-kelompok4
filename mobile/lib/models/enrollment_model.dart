import 'package:bimbingan_online/core/utils/json_utils.dart';
import 'package:bimbingan_online/models/class_model.dart';
import 'package:bimbingan_online/models/payment_model.dart';

class EnrollmentModel {
  const EnrollmentModel({
    required this.id,
    required this.classId,
    required this.status,
    this.classModel,
    this.latestPayment,
    this.payments = const [],
    this.createdAt,
  });

  factory EnrollmentModel.fromJson(Map<String, dynamic> j) {
    final cls = Json.map(j['class_room']);
    final latest = Json.map(j['latest_payment']);
    return EnrollmentModel(
      id: Json.intOf(j['id']) ?? 0,
      classId: Json.intOf(j['class_id']) ?? 0,
      status: Json.str(j['status']) ?? '',
      classModel: cls == null ? null : ClassModel.fromJson(cls),
      latestPayment: latest == null ? null : PaymentModel.fromJson(latest),
      payments: Json.list(j['payments']).map(PaymentModel.fromJson).toList(),
      createdAt: Json.date(j['created_at']),
    );
  }

  final int id;
  final int classId;
  final String status;
  final ClassModel? classModel;
  final PaymentModel? latestPayment;
  final List<PaymentModel> payments;
  final DateTime? createdAt;

  bool get canUploadProof => status == 'menunggu_pembayaran' || status == 'ditolak';
}
