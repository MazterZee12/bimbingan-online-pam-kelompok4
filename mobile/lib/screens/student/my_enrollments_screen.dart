import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/status.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/core/widgets/status_badge.dart';
import 'package:bimbingan_online/models/enrollment_model.dart';
import 'package:bimbingan_online/models/payment_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/screens/student/enrollment_detail_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// F04: daftar pendaftaran kelas dan riwayat pembayaran siswa.
class MyEnrollmentsScreen extends StatefulWidget {
  const MyEnrollmentsScreen({super.key});

  @override
  State<MyEnrollmentsScreen> createState() => _MyEnrollmentsScreenState();
}

class _MyEnrollmentsScreenState extends State<MyEnrollmentsScreen> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<List<EnrollmentModel>> _enrollments =
      AsyncProvider<List<EnrollmentModel>>(() => _services.enrollments.mine())..load();
  late final AsyncProvider<List<PaymentModel>> _payments =
      AsyncProvider<List<PaymentModel>>(() => _services.payments.mine())..load();
  int _tab = 0;

  @override
  void dispose() {
    _enrollments.dispose();
    _payments.dispose();
    super.dispose();
  }

  Future<void> _open(int enrollmentId) async {
    await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => EnrollmentDetailScreen(enrollmentId: enrollmentId)));
    _enrollments.load(silent: true);
    _payments.load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBars.basic('Pendaftaran dan pembayaran'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                ChoiceChip(label: const Text('Pendaftaran'), selected: _tab == 0, selectedColor: AppColors.indigoSoft, onSelected: (_) => setState(() => _tab = 0)),
                const SizedBox(width: 8),
                ChoiceChip(label: const Text('Riwayat pembayaran'), selected: _tab == 1, selectedColor: AppColors.indigoSoft, onSelected: (_) => setState(() => _tab = 1)),
              ],
            ),
          ),
          Expanded(child: _tab == 0 ? _enrollmentList() : _paymentList()),
        ],
      ),
    );
  }

  Widget _enrollmentList() {
    return AsyncView<List<EnrollmentModel>>(
      provider: _enrollments,
      isEmpty: (items) => items.isEmpty,
      emptyIcon: Icons.how_to_reg_outlined,
      emptyTitle: 'Belum ada pendaftaran',
      emptyMessage: 'Pilih kelas di menu Kelas lalu daftar.',
      builder: (context, items) => ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final e = items[i];
          return AppCard(
            onTap: () => _open(e.id),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(e.classModel?.name ?? 'Kelas', style: AppText.section.copyWith(fontSize: 15))),
                    StatusBadge(Status.enrollment(e.status)),
                  ],
                ),
                const SizedBox(height: 6),
                Text('${Fmt.rupiah(e.classModel?.fee)} • mendaftar ${Fmt.date(e.createdAt)}', style: AppText.caption),
                if (e.latestPayment?.note != null && e.latestPayment!.note!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('Catatan admin: ${e.latestPayment!.note}', style: AppText.bodyMuted.copyWith(fontSize: 13)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _paymentList() {
    return AsyncView<List<PaymentModel>>(
      provider: _payments,
      isEmpty: (items) => items.isEmpty,
      emptyIcon: Icons.receipt_long_outlined,
      emptyTitle: 'Belum ada pembayaran',
      emptyMessage: 'Riwayat bukti transfer yang Anda unggah tampil di sini.',
      builder: (context, items) => ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final p = items[i];
          return AppCard(
            onTap: () => _open(p.enrollmentId),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.className ?? 'Kelas', style: AppText.label.copyWith(fontSize: 14)),
                      Text('${p.bankName} • ${Fmt.dateTime(p.createdAt)}', style: AppText.caption),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(Fmt.rupiah(p.amount), style: AppText.label.copyWith(fontSize: 14)),
                    const SizedBox(height: 4),
                    StatusBadge(Status.payment(p.status)),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
