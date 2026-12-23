import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/assignment_tile.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/models/assignment_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/screens/shared/submissions_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:bimbingan_online/services/assignment_loader.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// F10: tugas yang masih memiliki jawaban belum dinilai, diurutkan dari yang paling banyak.
class TutorGradingPage extends StatefulWidget {
  const TutorGradingPage({super.key});

  @override
  State<TutorGradingPage> createState() => _TutorGradingPageState();
}

class _TutorGradingPageState extends State<TutorGradingPage> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<List<AssignmentModel>> _provider = AsyncProvider<List<AssignmentModel>>(() async {
    final all = await AssignmentLoader.loadAll(_services, studentMode: false);
    final pending = all.where((a) => a.pendingGrading > 0).toList()
      ..sort((a, b) => b.pendingGrading.compareTo(a.pendingGrading));
    return pending;
  })..load();

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _open(AssignmentModel a) async {
    await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => SubmissionsScreen(assignmentId: a.id)));
    _provider.load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBars.basic('Penilaian'),
      body: AsyncView<List<AssignmentModel>>(
        provider: _provider,
        isEmpty: (items) => items.isEmpty,
        emptyIcon: Icons.task_alt_rounded,
        emptyTitle: 'Semua sudah dinilai',
        emptyMessage: 'Jawaban baru yang perlu dinilai akan muncul di sini.',
        builder: (context, items) => ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) => AssignmentTile(assignment: items[i], studentView: false, showClass: true, onTap: () => _open(items[i])),
        ),
      ),
    );
  }
}
