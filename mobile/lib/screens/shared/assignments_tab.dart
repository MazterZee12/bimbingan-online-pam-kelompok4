import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/assignment_tile.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/models/assignment_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/screens/shared/assignment_detail_screen.dart';
import 'package:bimbingan_online/screens/shared/assignment_form_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// F08 (tutor kelola tugas) dan F09 (siswa melihat tugas dan status pengumpulan) untuk satu kelas.
class AssignmentsTab extends StatefulWidget {
  const AssignmentsTab({super.key, required this.classId, required this.className, required this.canManage});

  final int classId;
  final String className;
  final bool canManage;

  @override
  State<AssignmentsTab> createState() => _AssignmentsTabState();
}

class _AssignmentsTabState extends State<AssignmentsTab> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<List<AssignmentModel>> _provider = AsyncProvider<List<AssignmentModel>>(
    () => _services.assignments.list(widget.classId, className: widget.className),
  )..load();

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => AssignmentFormScreen(classId: widget.classId)));
    if (changed == true) _provider.load(silent: true);
  }

  Future<void> _open(AssignmentModel a) async {
    await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => AssignmentDetailScreen(assignmentId: a.id)));
    _provider.load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.canManage)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: AppButton(label: 'Buat tugas', icon: Icons.add_rounded, kind: AppButtonKind.secondary, onPressed: _create),
          ),
        Expanded(
          child: AsyncView<List<AssignmentModel>>(
            provider: _provider,
            isEmpty: (items) => items.isEmpty,
            emptyIcon: Icons.assignment_outlined,
            emptyTitle: 'Belum ada tugas',
            emptyMessage: widget.canManage ? 'Buat tugas pertama untuk kelas ini.' : 'Tutor belum memberikan tugas.',
            builder: (context, items) => ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => AssignmentTile(assignment: items[i], studentView: !widget.canManage, onTap: () => _open(items[i])),
            ),
          ),
        ),
      ],
    );
  }
}
