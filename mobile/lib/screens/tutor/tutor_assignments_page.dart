import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/assignment_tile.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/core/widgets/class_picker.dart';
import 'package:bimbingan_online/models/assignment_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/screens/shared/assignment_detail_screen.dart';
import 'package:bimbingan_online/screens/shared/assignment_form_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:bimbingan_online/services/assignment_loader.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// F08: semua tugas dari kelas yang diampu tutor.
class TutorAssignmentsPage extends StatefulWidget {
  const TutorAssignmentsPage({super.key});

  @override
  State<TutorAssignmentsPage> createState() => _TutorAssignmentsPageState();
}

class _TutorAssignmentsPageState extends State<TutorAssignmentsPage> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<List<AssignmentModel>> _provider =
      AsyncProvider<List<AssignmentModel>>(() => AssignmentLoader.loadAll(_services, studentMode: false))..load();

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final cls = await ClassPicker.pick(context, _services, title: 'Buat tugas untuk kelas');
    if (cls == null || !mounted) return;
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => AssignmentFormScreen(classId: cls.id)));
    if (changed == true) _provider.load(silent: true);
  }

  Future<void> _open(AssignmentModel a) async {
    await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => AssignmentDetailScreen(assignmentId: a.id)));
    _provider.load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBars.basic('Tugas'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Buat tugas'),
      ),
      body: AsyncView<List<AssignmentModel>>(
        provider: _provider,
        isEmpty: (items) => items.isEmpty,
        emptyIcon: Icons.assignment_outlined,
        emptyTitle: 'Belum ada tugas',
        emptyMessage: 'Buat tugas pertama untuk salah satu kelas Anda.',
        emptyActionLabel: 'Buat tugas',
        onEmptyAction: _create,
        builder: (context, items) => ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) => AssignmentTile(assignment: items[i], studentView: false, showClass: true, onTap: () => _open(items[i])),
        ),
      ),
    );
  }
}
