import 'package:bimbingan_online/core/network/api_client.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/json_utils.dart';
import 'package:bimbingan_online/models/assignment_model.dart';
import 'package:bimbingan_online/models/submission_model.dart';

/// F08 (kelola tugas), F09 (pengumpulan), F10 (penilaian).
class AssignmentApi {
  AssignmentApi(this._api);
  final ApiClient _api;

  Future<List<AssignmentModel>> list(int classId, {String? className}) async {
    final res = await _api.get('/classes/$classId/assignments');
    return Json.list(res['data']).map((e) => AssignmentModel.fromJson(e, className: className)).toList();
  }

  Future<AssignmentModel> show(int id) async {
    final res = await _api.get('/assignments/$id');
    return AssignmentModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<AssignmentModel> create(int classId, {required String title, String? instruction, required DateTime deadline, required double weight, String? attachmentPath}) async {
    final res = await _api.multipart(
      '/classes/$classId/assignments',
      fields: _fields(title, instruction, deadline, weight),
      files: {if (attachmentPath != null) 'attachment': attachmentPath},
    );
    return AssignmentModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<AssignmentModel> update(int id, {required String title, String? instruction, required DateTime deadline, required double weight, String? attachmentPath}) async {
    final res = await _api.multipart(
      '/assignments/$id',
      fields: _fields(title, instruction, deadline, weight),
      files: {if (attachmentPath != null) 'attachment': attachmentPath},
    );
    return AssignmentModel.fromJson(Json.map(res['data']) ?? {});
  }

  Future<void> delete(int id) async {
    await _api.delete('/assignments/$id');
  }

  /// F09: kumpulkan atau ubah jawaban.
  Future<SubmissionModel> submit(int assignmentId, {required String filePath, String? note}) async {
    final res = await _api.multipart(
      '/assignments/$assignmentId/submissions',
      fields: {if (note != null && note.isNotEmpty) 'note': note},
      files: {'file': filePath},
    );
    return SubmissionModel.fromJson(Json.map(res['data']) ?? {});
  }

  /// F10: daftar pengumpulan dan siswa yang belum mengumpulkan.
  Future<SubmissionBoard> board(int assignmentId) async {
    final res = await _api.get('/assignments/$assignmentId/submissions');
    return SubmissionBoard.fromJson(Json.map(res['data']) ?? {});
  }

  Future<GradeModel> grade(int submissionId, {required double score, String? feedback}) async {
    final res = await _api.put('/submissions/$submissionId/grade', body: {'score': score, 'feedback': feedback});
    return GradeModel.fromJson(Json.map(res['data']) ?? {});
  }

  Map<String, String> _fields(String title, String? instruction, DateTime deadline, double weight) => {
        'title': title,
        if (instruction != null && instruction.isNotEmpty) 'instruction': instruction,
        'deadline': Fmt.apiTime(deadline),
        'weight': weight.toString(),
      };
}
