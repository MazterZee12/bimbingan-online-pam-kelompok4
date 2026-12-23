import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/core/widgets/class_card.dart';
import 'package:bimbingan_online/models/class_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/screens/admin/class_form_screen.dart';
import 'package:bimbingan_online/screens/shared/class_detail_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// F03: daftar kelas bimbingan (admin).
class AdminClassesPage extends StatefulWidget {
  const AdminClassesPage({super.key});

  @override
  State<AdminClassesPage> createState() => _AdminClassesPageState();
}

class _AdminClassesPageState extends State<AdminClassesPage> {
  late final AppServices _services = context.read<AppServices>();
  final TextEditingController _search = TextEditingController();
  late AsyncProvider<List<ClassModel>> _provider = _make();

  AsyncProvider<List<ClassModel>> _make() {
    return AsyncProvider<List<ClassModel>>(() => _services.classes.list(q: _search.text.trim()))..load();
  }

  void _reload() {
    final old = _provider;
    setState(() => _provider = _make());
    old.dispose();
  }

  @override
  void dispose() {
    _search.dispose();
    _provider.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => const ClassFormScreen()));
    if (changed == true) _provider.load(silent: true);
  }

  Future<void> _open(ClassModel c) async {
    await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => ClassDetailScreen(classId: c.id)));
    _provider.load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBars.basic('Kelas'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah kelas'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _search,
              style: AppText.body,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _reload(),
              decoration: InputDecoration(
                hintText: 'Cari nama kelas atau mata pelajaran',
                hintStyle: AppText.bodyMuted,
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                suffixIcon: IconButton(
                  onPressed: () {
                    _search.clear();
                    _reload();
                  },
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.indigo)),
              ),
            ),
          ),
          Expanded(
            child: AsyncView<List<ClassModel>>(
              provider: _provider,
              isEmpty: (items) => items.isEmpty,
              emptyIcon: Icons.menu_book_outlined,
              emptyTitle: 'Belum ada kelas',
              emptyMessage: 'Tambahkan kelas bimbingan pertama.',
              emptyActionLabel: 'Tambah kelas',
              onEmptyAction: _add,
              builder: (context, items) => ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => ClassCard(model: items[i], showActive: true, onTap: () => _open(items[i])),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
