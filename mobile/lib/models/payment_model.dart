import 'package:bimbingan_online/core/utils/json_utils.dart';

class PaymentModel {
  const PaymentModel({
    required this.id,
    required this.enrollmentId,
    required this.amount,
    required this.bankName,
    required this.senderName,
    required this.status,
    this.note,
    this.proofUrl,
    this.createdAt,
    this.verifiedAt,
    this.studentName,
    this.studentEmail,
    this.className,
    this.verifierName,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> j) {
    final enrollment = Json.map(j['enrollment']);
    final user = Json.map(enrollment?['user']);
    final cls = Json.map(enrollment?['class_room']);
    final verifier = Json.map(j['verifier']);
    return PaymentModel(
      id: Json.intOf(j['id']) ?? 0,
      enrollmentId: Json.intOf(j['enrollment_id']) ?? 0,
      amount: Json.doubleOf(j['amount']) ?? 0,
      bankName: Json.str(j['bank_name']) ?? '',
      senderName: Json.str(j['sender_name']) ?? '',
      status: Json.str(j['status']) ?? '',
      note: Json.str(j['note']),
      proofUrl: Json.str(j['proof_url']),
      createdAt: Json.date(j['created_at']),
      verifiedAt: Json.date(j['verified_at']),
      studentName: Json.str(user?['name']),
      studentEmail: Json.str(user?['email']),
      className: Json.str(cls?['name']),
      verifierName: Json.str(verifier?['name']),
    );
  }

  final int id;
  final int enrollmentId;
  final double amount;
  final String bankName;
  final String senderName;
  final String status;
  final String? note;
  final String? proofUrl;
  final DateTime? createdAt;
  final DateTime? verifiedAt;
  final String? studentName;
  final String? studentEmail;
  final String? className;
  final String? verifierName;

  bool get isPending => status == 'menunggu_verifikasi';
}
