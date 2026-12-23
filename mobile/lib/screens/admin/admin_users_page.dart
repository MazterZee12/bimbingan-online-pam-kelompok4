import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/status.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/core/widgets/avatar.dart';
import 'package:bimbingan_online/core/widgets/status_badge.dart';
import 'package:bimbingan_online/models/user_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/screens/admin/user_detail_screen.dart';
import 'package:bimbingan_online/screens/admin/user_form_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// F02: daftar pengguna dengan pencarian dan filter role.
class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({super.key});

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  late final AppServices _services = context.read<AppServices>();
  final TextEditingController _search = TextEditingController();
  late AsyncProvider<List<UserModel>> _provider = _make();
  String? _role;

  static const _roles = [('admin', 'Admin'), ('tutor', 'Tutor'), ('siswa', 'Siswa')];

  AsyncProvider<List<UserModel>> _make() {
    return AsyncProvider<List<UserModel>>(() => _services.users.list(role: _role, q: _search.text.trim()))..load();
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
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => const UserFormScreen()));
    if (changed == true) _provider.load(silent: true);
  }

  Future<void> _open(UserModel u) async {
    await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => UserDetailScreen(user: u)));
    _provider.load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBars.basic('Pengguna'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _search,
              style: AppText.body,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _reload(),
              decoration: InputDecoration(
                hintText: 'Cari nama atau email',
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
                    selected: _role == null,
                    selectedColor: AppColors.indigoSoft,
                    onSelected: (_) {
                      _role = null;
                      _reload();
                    },
                  ),
                ),
                for (final r in _roles)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(r.$2),
                      selected: _role == r.$1,
                      selectedColor: AppColors.indigoSoft,
                      onSelected: (_) {
                        _role = r.$1;
                        _reload();
                      },
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: AsyncView<List<UserModel>>(
              provider: _provider,
              isEmpty: (items) => items.isEmpty,
              emptyIcon: Icons.people_outline_rounded,
              emptyTitle: 'Pengguna tidak ditemukan',
              emptyMessage: 'Coba kata kunci atau filter lain, atau tambahkan pengguna baru.',
              builder: (context, items) => ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final u = items[i];
                  return AppCard(
                    onTap: () => _open(u),
                    child: Row(
                      children: [
                        Avatar(name: u.name),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(u.name, style: AppText.label.copyWith(fontSize: 14)),
                              Text(u.email, style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            StatusBadge.text(Status.roleLabel(u.role), Tone.indigo),
                            if (!u.isActive) ...[
                              const SizedBox(height: 4),
                              StatusBadge(Status.userActive(false)),
                            ],
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
