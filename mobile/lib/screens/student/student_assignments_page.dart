import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/assignment_tile.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/models/assignment_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/screens/shared/assignment_detail_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:bimbingan_online/services/assignment_loader.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// F09: semua tugas dari kelas yang diikuti, dengan filter status pengumpulan.
class StudentAssignmentsPage extends StatefulWidget {
  const StudentAssignmentsPage({super.key});

  @override
  State<StudentAssignmentsPage> createState() => _StudentAssignmentsPageState();
}

class _StudentAssignmentsPageState extends State<StudentAssignmentsPage> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<List<AssignmentModel>> _provider =
      AsyncProvider<List<AssignmentModel>>(() => AssignmentLoader.loadAll(_services, studentMode: true))..load();
  int _filter = 0;

  static const _labels = ['Semua', 'Belum dikumpulkan', 'Terkumpul', 'Dinilai'];

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  List<AssignmentModel> _apply(List<AssignmentModel> all) {
    switch (_filter) {
      case 1:
        return all.where((a) => a.mySubmission == null).toList();
      case 2:
        return all.where((a) => a.mySubmission != null && a.mySubmission!.grade == null).toList();
      case 3:
        return all.where((a) => a.mySubmission?.grade != null).toList();
      default:
        return all;
    }
  }

  Future<void> _open(AssignmentModel a) async {
    await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => AssignmentDetailScreen(assignmentId: a.id)));
    _provider.load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBars.basic('Tugas'),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              children: [
                for (var i = 0; i < _labels.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_labels[i]),
                      selected: _filter == i,
                      selectedColor: AppColors.indigoSoft,
                      onSelected: (_) => setState(() => _filter = i),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: AsyncView<List<AssignmentModel>>(
              provider: _provider,
              isEmpty: (all) => _apply(all).isEmpty,
              emptyIcon: Icons.assignment_outlined,
              emptyTitle: 'Tidak ada tugas',
              emptyMessage: 'Tugas dari kelas yang Anda ikuti akan tampil di sini.',
              builder: (context, all) {
                final items = _apply(all);
                return ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => AssignmentTile(assignment: items[i], studentView: true, showClass: true, onTap: () => _open(items[i])),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
