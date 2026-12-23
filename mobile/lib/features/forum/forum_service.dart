import 'package:cloud_firestore/cloud_firestore.dart';

class ForumMessage {
  const ForumMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.text,
    required this.createdAt,
  });

  factory ForumMessage.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    final ts = d['createdAt'];
    return ForumMessage(
      id: doc.id,
      senderId: '${d['senderId'] ?? ''}',
      senderName: '${d['senderName'] ?? 'Pengguna'}',
      senderRole: '${d['senderRole'] ?? ''}',
      text: '${d['text'] ?? ''}',
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }

  final String id;
  final String senderId;
  final String senderName;
  final String senderRole;
  final String text;
  final DateTime createdAt;
}

/// F16: forum diskusi per kelas di Cloud Firestore. Aturan akses ada di firestore.rules (backend).
class ForumService {
  CollectionReference<Map<String, dynamic>> _messages(int classId) =>
      FirebaseFirestore.instance.collection('classes').doc('$classId').collection('messages');

  Stream<List<ForumMessage>> watch(int classId) => _messages(classId)
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map((snap) => snap.docs.map(ForumMessage.fromDoc).toList());

  /// Tepat lima field, sesuai aturan keamanan Firestore.
  Future<void> send({
    required int classId,
    required String senderId,
    required String senderName,
    required String senderRole,
    required String text,
  }) async {
    await _messages(classId).add({
      'senderId': senderId,
      'senderName': senderName,
      'senderRole': senderRole,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(int classId, String messageId) => _messages(classId).doc(messageId).delete();
}
