import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/status.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/avatar.dart';
import 'package:bimbingan_online/core/widgets/confirm_dialog.dart';
import 'package:bimbingan_online/core/widgets/info_row.dart';
import 'package:bimbingan_online/core/widgets/status_badge.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/models/user_model.dart';
import 'package:bimbingan_online/screens/admin/user_form_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class UserDetailScreen extends StatefulWidget {
  const UserDetailScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  late UserModel _user = widget.user;
  bool _busy = false;

  Future<void> _edit() async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => UserFormScreen(existing: _user)));
    if (changed != true || !mounted) return;
    try {
      final fresh = await context.read<AppServices>().users.show(_user.id);
      if (mounted) setState(() => _user = fresh);
    } catch (e) {
      if (mounted) Toast.error(context, e);
    }
  }

  Future<void> _toggle() async {
    final next = !_user.isActive;
    final ok = await ConfirmDialog.show(
      context,
      title: next ? 'Aktifkan akun?' : 'Nonaktifkan akun?',
      message: next
          ? '${_user.name} dapat masuk dan memakai aplikasi lagi.'
          : '${_user.name} tidak akan bisa masuk sampai akunnya diaktifkan kembali.',
      confirmLabel: next ? 'Aktifkan' : 'Nonaktifkan',
      danger: !next,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      final updated = await context.read<AppServices>().users.setActive(_user.id, next);
      if (mounted) setState(() => _user = updated);
    } catch (e) {
      if (mounted) Toast.error(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = _user;
    return Scaffold(
      appBar: AppBars.basic('Detail pengguna'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              children: [
                Avatar(name: u.name, size: 72),
                const SizedBox(height: 12),
                Text(u.name, style: AppText.title),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    StatusBadge.text(Status.roleLabel(u.role), Tone.indigo),
                    StatusBadge(Status.userActive(u.isActive)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoRow(icon: Icons.mail_outline_rounded, text: u.email),
                const SizedBox(height: 8),
                InfoRow(icon: Icons.phone_outlined, text: (u.phone == null || u.phone!.isEmpty) ? 'Nomor telepon belum diisi' : u.phone!),
                const SizedBox(height: 8),
                InfoRow(icon: Icons.event_outlined, text: 'Terdaftar ${Fmt.date(u.createdAt)}'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppButton(label: 'Ubah data', icon: Icons.edit_outlined, kind: AppButtonKind.secondary, onPressed: _edit),
          const SizedBox(height: 10),
          AppButton(
            label: u.isActive ? 'Nonaktifkan akun' : 'Aktifkan akun',
            icon: u.isActive ? Icons.block_rounded : Icons.check_circle_outline_rounded,
            kind: u.isActive ? AppButtonKind.danger : AppButtonKind.primary,
            loading: _busy,
            onPressed: _toggle,
          ),
        ],
      ),
    );
  }
}
