import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/status.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/core/widgets/status_badge.dart';
import 'package:bimbingan_online/models/payment_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/screens/admin/payment_detail_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// F05: daftar pembayaran masuk dengan filter status. Bawaannya menampilkan yang menunggu verifikasi.
class AdminPaymentsPage extends StatefulWidget {
  const AdminPaymentsPage({super.key});

  @override
  State<AdminPaymentsPage> createState() => _AdminPaymentsPageState();
}

class _AdminPaymentsPageState extends State<AdminPaymentsPage> {
  late final AppServices _services = context.read<AppServices>();
  late AsyncProvider<List<PaymentModel>> _provider = _make();
  String? _status = 'menunggu_verifikasi';

  static const _filters = [
    ('menunggu_verifikasi', 'Menunggu'),
    ('disetujui', 'Disetujui'),
    ('ditolak', 'Ditolak'),
    (null, 'Semua'),
  ];

  AsyncProvider<List<PaymentModel>> _make() {
    return AsyncProvider<List<PaymentModel>>(() => _services.payments.all(status: _status))..load();
  }

  void _reload() {
    final old = _provider;
    setState(() => _provider = _make());
    old.dispose();
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _open(PaymentModel p) async {
    await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => PaymentDetailScreen(paymentId: p.id)));
    _provider.load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBars.basic('Verifikasi pembayaran'),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              children: [
                for (final f in _filters)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f.$2),
                      selected: _status == f.$1,
                      selectedColor: AppColors.indigoSoft,
                      onSelected: (_) {
                        _status = f.$1;
                        _reload();
                      },
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: AsyncView<List<PaymentModel>>(
              provider: _provider,
              isEmpty: (items) => items.isEmpty,
              emptyIcon: Icons.receipt_long_outlined,
              emptyTitle: 'Tidak ada pembayaran',
              emptyMessage: 'Pembayaran dengan status ini belum ada.',
              builder: (context, items) => ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final p = items[i];
                  return AppCard(
                    onTap: () => _open(p),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.studentName ?? 'Siswa', style: AppText.label.copyWith(fontSize: 14)),
                              Text(p.className ?? 'Kelas', style: AppText.caption.copyWith(color: AppColors.indigo)),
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
            ),
          ),
        ],
      ),
    );
  }
}
