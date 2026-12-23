import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/core/widgets/class_card.dart';
import 'package:bimbingan_online/models/class_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/screens/shared/recap_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Memilih kelas yang akan dilihat rekap nilainya.
class RecapClassPickerScreen extends StatefulWidget {
  const RecapClassPickerScreen({super.key});

  @override
  State<RecapClassPickerScreen> createState() => _RecapClassPickerScreenState();
}

class _RecapClassPickerScreenState extends State<RecapClassPickerScreen> {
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
      appBar: AppBars.basic('Pilih kelas'),
      body: AsyncView<List<ClassModel>>(
        provider: _provider,
        isEmpty: (items) => items.isEmpty,
        emptyIcon: Icons.menu_book_outlined,
        emptyTitle: 'Belum ada kelas',
        emptyMessage: 'Kelas yang Anda ampu akan tampil di sini.',
        builder: (context, items) => ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => ClassCard(
            model: items[i],
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => RecapScreen(classId: items[i].id, className: items[i].name)),
            ),
          ),
        ),
      ),
    );
  }
}
