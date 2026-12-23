import 'package:bimbingan_online/core/config/app_config.dart';
import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/validators.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/app_text_field.dart';
import 'package:bimbingan_online/core/widgets/file_field.dart';
import 'package:bimbingan_online/core/widgets/file_pick.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/models/enrollment_model.dart';
import 'package:bimbingan_online/providers/auth_provider.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// F04: unggah bukti transfer pembayaran kelas.
class PaymentUploadScreen extends StatefulWidget {
  const PaymentUploadScreen({super.key, required this.enrollment});

  final EnrollmentModel enrollment;

  @override
  State<PaymentUploadScreen> createState() => _PaymentUploadScreenState();
}

class _PaymentUploadScreenState extends State<PaymentUploadScreen> {
  final _form = GlobalKey<FormState>();
  final _bank = TextEditingController();
  late final TextEditingController _sender = TextEditingController(text: context.read<AuthProvider>().user?.name ?? '');
  late final TextEditingController _amount = TextEditingController(
    text: (widget.enrollment.classModel?.fee ?? 0).round().toString(),
  );
  LocalFile? _proof;
  String? _proofError;
  bool _saving = false;

  @override
  void dispose() {
    _bank.dispose();
    _sender.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final picked = await FilePick.chooseProof(context);
    if (picked != null) {
      setState(() {
        _proof = picked;
        _proofError = null;
      });
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_proof == null) {
      setState(() => _proofError = 'Bukti transfer wajib diunggah.');
      return;
    }
    setState(() => _saving = true);
    try {
      await context.read<AppServices>().enrollments.uploadProof(
            enrollmentId: widget.enrollment.id,
            bankName: _bank.text.trim(),
            senderName: _sender.text.trim(),
            amount: double.parse(_amount.text.trim()),
            proofPath: _proof!.path,
          );
      if (mounted) {
        Toast.show(context, 'Bukti transfer terkirim. Menunggu verifikasi admin.');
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
    final cls = widget.enrollment.classModel;
    return Scaffold(
      appBar: AppBars.basic('Pembayaran kelas'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(cls?.name ?? 'Kelas', style: AppText.section),
                            const SizedBox(height: 2),
                            const Text('Biaya kelas', style: AppText.caption),
                          ],
                        ),
                      ),
                      Text(Fmt.rupiah(cls?.fee), style: AppText.title.copyWith(color: AppColors.indigo)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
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
                            AppConfig.paymentInstruction,
                            style: TextStyle(fontFamily: AppText.family, fontSize: 12, height: 1.5, color: AppColors.info),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                AppTextField(controller: _bank, label: 'Nama bank', hint: 'Contoh: BCA, BRI, Mandiri', prefixIcon: Icons.account_balance_outlined, validator: (v) => Validators.required(v, 'Nama bank')),
                const SizedBox(height: 14),
                AppTextField(controller: _sender, label: 'Nama pengirim', prefixIcon: Icons.person_outline_rounded, validator: (v) => Validators.required(v, 'Nama pengirim')),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _amount,
                  label: 'Nominal transfer (Rp)',
                  keyboardType: TextInputType.number,
                  prefixIcon: Icons.payments_outlined,
                  validator: (v) => Validators.number(v, label: 'Nominal', min: 0),
                ),
                const SizedBox(height: 14),
                FileField(label: 'Bukti transfer', file: _proof, onPick: _pick, onClear: () => setState(() => _proof = null), hint: 'Ambil foto, galeri, atau berkas'),
                if (_proofError != null) ...[
                  const SizedBox(height: 6),
                  Text(_proofError!, style: AppText.caption.copyWith(color: AppColors.error)),
                ],
                const SizedBox(height: 24),
                AppButton(label: 'Kirim bukti transfer', loading: _saving, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
