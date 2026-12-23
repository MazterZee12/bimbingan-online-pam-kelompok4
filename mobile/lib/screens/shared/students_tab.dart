import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/core/widgets/avatar.dart';
import 'package:bimbingan_online/models/user_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Daftar peserta aktif sebuah kelas (admin dan tutor).
class StudentsTab extends StatefulWidget {
  const StudentsTab({super.key, required this.classId});

  final int classId;

  @override
  State<StudentsTab> createState() => _StudentsTabState();
}

class _StudentsTabState extends State<StudentsTab> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<List<UserModel>> _provider =
      AsyncProvider<List<UserModel>>(() => _services.classes.students(widget.classId))..load();

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AsyncView<List<UserModel>>(
      provider: _provider,
      isEmpty: (items) => items.isEmpty,
      emptyIcon: Icons.groups_outlined,
      emptyTitle: 'Belum ada peserta aktif',
      emptyMessage: 'Siswa muncul di sini setelah pembayarannya disetujui admin.',
      builder: (context, items) => ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final s = items[i];
          return AppCard(
            child: Row(
              children: [
                Avatar(name: s.name),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.name, style: AppText.label.copyWith(fontSize: 14)),
                      Text(s.email, style: AppText.caption),
                      if (s.phone != null && s.phone!.isNotEmpty) Text(s.phone!, style: AppText.caption),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
