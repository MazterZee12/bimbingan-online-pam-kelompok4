import 'package:bimbingan_online/models/assignment_model.dart';
import 'package:bimbingan_online/services/app_services.dart';

class AssignmentLoader {
  /// Semua tugas dari semua kelas pengguna: siswa memakai kelas yang diikuti, tutor kelas yang diampu.
  static Future<List<AssignmentModel>> loadAll(AppServices services, {required bool studentMode}) async {
    final classes = await services.classes.list(mine: studentMode);
    final lists = await Future.wait(classes.map((c) => services.assignments.list(c.id, className: c.name)));
    final all = [for (final list in lists) ...list];
    final far = DateTime(2100);
    all.sort((a, b) => (a.deadline ?? far).compareTo(b.deadline ?? far));
    return all;
  }
}
