import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/core/widgets/class_card.dart';
import 'package:bimbingan_online/models/class_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/screens/shared/class_detail_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// F04: kelas yang diikuti dan katalog kelas dengan pencarian dan filter tingkat.
class StudentClassesPage extends StatefulWidget {
  const StudentClassesPage({super.key});

  @override
  State<StudentClassesPage> createState() => _StudentClassesPageState();
}

class _StudentClassesPageState extends State<StudentClassesPage> {
  late final AppServices _services = context.read<AppServices>();
  final TextEditingController _search = TextEditingController();
  late AsyncProvider<List<ClassModel>> _provider = _make();
  bool _catalog = false;
  String? _level;

  static const _levels = ['SD', 'SMP', 'SMA', 'Umum'];

  AsyncProvider<List<ClassModel>> _make() {
    final query = _search.text.trim();
    return AsyncProvider<List<ClassModel>>(
      () => _services.classes.list(q: _catalog ? query : null, level: _catalog ? _level : null, mine: !_catalog),
    )..load();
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

  Future<void> _open(ClassModel c) async {
    await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => ClassDetailScreen(classId: c.id)));
    _provider.load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBars.basic('Kelas'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Kelas saya'),
                  selected: !_catalog,
                  selectedColor: AppColors.indigoSoft,
                  onSelected: (_) {
                    _catalog = false;
                    _reload();
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Katalog'),
                  selected: _catalog,
                  selectedColor: AppColors.indigoSoft,
                  onSelected: (_) {
                    _catalog = true;
                    _reload();
                  },
                ),
              ],
            ),
          ),
          if (_catalog) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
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
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Semua'),
                      selected: _level == null,
                      selectedColor: AppColors.indigoSoft,
                      onSelected: (_) {
                        _level = null;
                        _reload();
                      },
                    ),
                  ),
                  for (final level in _levels)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(level),
                        selected: _level == level,
                        selectedColor: AppColors.indigoSoft,
                        onSelected: (_) {
                          _level = level;
                          _reload();
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
          Expanded(
            child: AsyncView<List<ClassModel>>(
              provider: _provider,
              isEmpty: (items) => items.isEmpty,
              emptyIcon: _catalog ? Icons.search_off_rounded : Icons.menu_book_outlined,
              emptyTitle: _catalog ? 'Kelas tidak ditemukan' : 'Belum mengikuti kelas',
              emptyMessage: _catalog ? 'Coba kata kunci atau tingkat lain.' : 'Buka Katalog untuk memilih kelas lalu daftar.',
              emptyActionLabel: _catalog ? null : 'Buka katalog',
              onEmptyAction: _catalog
                  ? null
                  : () {
                      _catalog = true;
                      _reload();
                    },
              builder: (context, items) => ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => ClassCard(model: items[i], showEnrollment: true, onTap: () => _open(items[i])),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
