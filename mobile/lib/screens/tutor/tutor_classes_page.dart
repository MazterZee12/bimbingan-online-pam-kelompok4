import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/core/widgets/class_card.dart';
import 'package:bimbingan_online/models/class_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/screens/shared/class_detail_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Kelas yang diampu tutor. Dari sini tutor mengelola siswa, materi, tugas, pengumuman, jadwal, forum, dan nilai.
class TutorClassesPage extends StatefulWidget {
  const TutorClassesPage({super.key});

  @override
  State<TutorClassesPage> createState() => _TutorClassesPageState();
}

class _TutorClassesPageState extends State<TutorClassesPage> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<List<ClassModel>> _provider = AsyncProvider<List<ClassModel>>(() => _services.classes.list())..load();

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBars.basic('Kelas saya'),
      body: AsyncView<List<ClassModel>>(
        provider: _provider,
        isEmpty: (items) => items.isEmpty,
        emptyIcon: Icons.menu_book_outlined,
        emptyTitle: 'Belum ada kelas',
        emptyMessage: 'Admin akan menugaskan kelas kepada Anda.',
        builder: (context, items) => ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => ClassCard(
            model: items[i],
            onTap: () async {
              await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => ClassDetailScreen(classId: items[i].id)));
              _provider.load(silent: true);
            },
          ),
        ),
      ),
    );
  }
}
