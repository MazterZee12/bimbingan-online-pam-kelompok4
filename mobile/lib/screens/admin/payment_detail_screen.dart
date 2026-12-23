import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/status.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/confirm_dialog.dart';
import 'package:bimbingan_online/core/widgets/info_row.dart';
import 'package:bimbingan_online/core/widgets/proof_viewer.dart';
import 'package:bimbingan_online/core/widgets/section_header.dart';
import 'package:bimbingan_online/core/widgets/state_views.dart';
import 'package:bimbingan_online/core/widgets/status_badge.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/models/payment_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// F05: detail pembayaran, pratinjau bukti transfer, setujui atau tolak dengan catatan.
class PaymentDetailScreen extends StatefulWidget {
  const PaymentDetailScreen({super.key, required this.paymentId});

  final int paymentId;

  @override
  State<PaymentDetailScreen> createState() => _PaymentDetailScreenState();
}

class _PaymentDetailScreenState extends State<PaymentDetailScreen> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<PaymentModel> _provider =
      AsyncProvider<PaymentModel>(() => _services.payments.show(widget.paymentId))..load();
  bool _busy = false;

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _approve(PaymentModel p) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Setujui pembayaran?',
      message: '${p.studentName ?? 'Siswa'} akan menjadi peserta aktif kelas ${p.className ?? ''}.',
      confirmLabel: 'Setujui',
    );
    if (!ok) return;
    await _run(() => _services.payments.approve(p.id), 'Pembayaran disetujui.');
  }

  Future<void> _reject(PaymentModel p) async {
    final note = await PromptDialog.show(
      context,
      title: 'Tolak pembayaran',
      label: 'Alasan penolakan',
      hint: 'Contoh: nominal tidak sesuai atau bukti tidak terbaca',
      confirmLabel: 'Tolak',
    );
    if (note == null) return;
    await _run(() => _services.payments.reject(p.id, note), 'Pembayaran ditolak.');
  }

  Future<void> _run(Future<void> Function() action, String success) async {
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      Toast.show(context, success);
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) Toast.error(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBars.basic('Detail pembayaran'),
      body: ChangeNotifierProvider<AsyncProvider<PaymentModel>>.value(
        value: _provider,
        child: Consumer<AsyncProvider<PaymentModel>>(
          builder: (context, state, _) {
            final p = state.data;
            if (p == null) return state.error != null ? ErrorState(message: state.error!, onRetry: state.load) : const ListSkeleton(count: 3);
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(Fmt.rupiah(p.amount), style: AppText.heading)),
                          StatusBadge(Status.payment(p.status)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      InfoRow(icon: Icons.person_outline_rounded, text: '${p.studentName ?? 'Siswa'} (${p.studentEmail ?? ''})'),
                      const SizedBox(height: 6),
                      InfoRow(icon: Icons.menu_book_outlined, text: p.className ?? 'Kelas'),
                      const SizedBox(height: 6),
                      InfoRow(icon: Icons.account_balance_outlined, text: '${p.bankName}, pengirim ${p.senderName}'),
                      const SizedBox(height: 6),
                      InfoRow(icon: Icons.schedule_rounded, text: 'Diunggah ${Fmt.dateTime(p.createdAt)}'),
                      if (!p.isPending) ...[
                        const SizedBox(height: 6),
                        InfoRow(icon: Icons.verified_outlined, text: 'Diproses ${Fmt.dateTime(p.verifiedAt)} oleh ${p.verifierName ?? 'admin'}'),
                      ],
                      if (p.note != null && p.note!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: p.status == 'ditolak' ? AppColors.errorSoft : AppColors.slateSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Padding(padding: const EdgeInsets.all(10), child: Text('Catatan: ${p.note}', style: AppText.body.copyWith(fontSize: 13))),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(title: 'Bukti transfer'),
                const SizedBox(height: 8),
                if (p.proofUrl != null) ProofViewer(url: p.proofUrl!) else const AppCard(child: Text('Bukti transfer tidak tersedia.', style: AppText.bodyMuted)),
                if (p.isPending) ...[
                  const SizedBox(height: 24),
                  AppButton(label: 'Setujui pembayaran', icon: Icons.check_rounded, loading: _busy, onPressed: () => _approve(p)),
                  const SizedBox(height: 10),
                  AppButton(label: 'Tolak pembayaran', icon: Icons.close_rounded, kind: AppButtonKind.danger, onPressed: _busy ? null : () => _reject(p)),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
