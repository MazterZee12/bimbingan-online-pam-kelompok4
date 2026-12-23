import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/status.dart';
import 'package:bimbingan_online/core/utils/validators.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_text_field.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/models/user_model.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// F02: tambah atau ubah pengguna. Akun baru didaftarkan lewat email, lalu orangnya masuk dengan email yang sama.
class UserFormScreen extends StatefulWidget {
  const UserFormScreen({super.key, this.existing});

  final UserModel? existing;

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(text: widget.existing?.name ?? '');
  late final TextEditingController _email = TextEditingController(text: widget.existing?.email ?? '');
  late final TextEditingController _phone = TextEditingController(text: widget.existing?.phone ?? '');
  late String _role = widget.existing?.role ?? 'tutor';
  bool _saving = false;

  bool get _editing => widget.existing != null;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final api = context.read<AppServices>().users;
    final phone = _phone.text.trim().isEmpty ? null : _phone.text.trim();
    try {
      if (_editing) {
        await api.update(widget.existing!.id, name: _name.text.trim(), role: _role, phone: phone);
      } else {
        await api.create(name: _name.text.trim(), email: _email.text.trim(), role: _role, phone: phone);
      }
      if (mounted) {
        Toast.show(context, _editing ? 'Pengguna diperbarui.' : 'Pengguna terdaftar. Minta mereka masuk dengan email yang sama.');
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) Toast.error(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBars.basic(_editing ? 'Ubah pengguna' : 'Tambah pengguna'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextField(controller: _name, label: 'Nama lengkap', prefixIcon: Icons.person_outline_rounded, validator: (v) => Validators.required(v, 'Nama')),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _email,
                  label: 'Email',
                  enabled: !_editing,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.mail_outline_rounded,
                  validator: Validators.email,
                ),
                const SizedBox(height: 14),
                AppTextField(controller: _phone, label: 'Nomor telepon (opsional)', keyboardType: TextInputType.phone, prefixIcon: Icons.phone_outlined),
                const SizedBox(height: 14),
                const Text('Role', style: AppText.label),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final r in const ['admin', 'tutor', 'siswa'])
                      ChoiceChip(
                        label: Text(Status.roleLabel(r)),
                        selected: _role == r,
                        selectedColor: AppColors.indigoSoft,
                        onSelected: (_) => setState(() => _role = r),
                      ),
                  ],
                ),
                if (!_editing) ...[
                  const SizedBox(height: 16),
                  DecoratedBox(
                    decoration: BoxDecoration(color: AppColors.infoSoft, borderRadius: BorderRadius.circular(12)),
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline_rounded, size: 18, color: AppColors.info),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Pengguna ini mendaftar atau masuk di aplikasi dengan email di atas. Role langsung terbaca dari data ini.',
                              style: TextStyle(fontFamily: AppText.family, fontSize: 12, height: 1.5, color: AppColors.info),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                AppButton(label: _editing ? 'Simpan perubahan' : 'Daftarkan pengguna', loading: _saving, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
