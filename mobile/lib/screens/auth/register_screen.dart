import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/validators.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_text_field.dart';
import 'package:bimbingan_online/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    final ok = await context.read<AuthProvider>().register(_name.text, _email.text, _password.text);
    if (ok && mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBars.basic('Daftar akun'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Buat akun baru', style: AppText.title),
                const SizedBox(height: 4),
                const Text('Akun baru otomatis berperan sebagai siswa.', style: AppText.bodyMuted),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.infoSoft, borderRadius: BorderRadius.circular(12)),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline_rounded, size: 18, color: AppColors.info),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Tutor dan admin didaftarkan oleh admin. Daftar dengan email yang sama agar peran Anda terbaca otomatis.',
                          style: TextStyle(fontFamily: AppText.family, fontSize: 12, height: 1.5, color: AppColors.info),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (auth.error != null) ...[
                  Text(auth.error!, style: AppText.caption.copyWith(color: AppColors.error, fontSize: 13)),
                  const SizedBox(height: 12),
                ],
                AppTextField(
                  controller: _name,
                  label: 'Nama lengkap',
                  hint: 'Nama sesuai identitas',
                  prefixIcon: Icons.person_outline_rounded,
                  validator: (v) => Validators.required(v, 'Nama'),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _email,
                  label: 'Email',
                  hint: 'nama@email.com',
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.mail_outline_rounded,
                  validator: Validators.email,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                PasswordField(controller: _password, validator: Validators.password, textInputAction: TextInputAction.next),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _confirm,
                  label: 'Ulangi kata sandi',
                  textInputAction: TextInputAction.done,
                  validator: (v) => v == _password.text ? null : 'Kata sandi tidak sama',
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 24),
                AppButton(label: 'Daftar', loading: auth.busy, onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
