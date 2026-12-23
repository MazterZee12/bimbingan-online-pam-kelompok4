import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/validators.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_text_field.dart';
import 'package:bimbingan_online/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfileEditSheet extends StatefulWidget {
  const ProfileEditSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => const ProfileEditSheet(),
    );
  }

  @override
  State<ProfileEditSheet> createState() => _ProfileEditSheetState();
}

class _ProfileEditSheetState extends State<ProfileEditSheet> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _name = TextEditingController(text: user?.name ?? '');
    _phone = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await context.read<AuthProvider>().updateProfile(name: _name.text.trim(), phone: _phone.text.trim().isEmpty ? null : _phone.text.trim());
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ubah profil', style: AppText.section),
            const SizedBox(height: 16),
            AppTextField(controller: _name, label: 'Nama lengkap', prefixIcon: Icons.person_outline_rounded, validator: (v) => Validators.required(v, 'Nama')),
            const SizedBox(height: 14),
            AppTextField(controller: _phone, label: 'Nomor telepon', hint: '08xxxxxxxxxx', keyboardType: TextInputType.phone, prefixIcon: Icons.phone_outlined),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: AppText.caption),
            ],
            const SizedBox(height: 20),
            AppButton(label: 'Simpan', loading: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
