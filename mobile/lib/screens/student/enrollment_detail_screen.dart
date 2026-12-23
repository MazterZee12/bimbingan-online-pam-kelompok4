import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/status.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/info_row.dart';
import 'package:bimbingan_online/core/widgets/proof_viewer.dart';
import 'package:bimbingan_online/core/widgets/section_header.dart';
import 'package:bimbingan_online/core/widgets/state_views.dart';
import 'package:bimbingan_online/core/widgets/status_badge.dart';
import 'package:bimbingan_online/models/enrollment_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/screens/student/payment_upload_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Detail pendaftaran: status, riwayat pembayaran, alasan penolakan, dan unggah ulang bukti.
class EnrollmentDetailScreen extends StatefulWidget {
  const EnrollmentDetailScreen({super.key, required this.enrollmentId});

  final int enrollmentId;

  @override
  State<EnrollmentDetailScreen> createState() => _EnrollmentDetailScreenState();
}

class _EnrollmentDetailScreenState extends State<EnrollmentDetailScreen> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<EnrollmentModel> _provider =
      AsyncProvider<EnrollmentModel>(() => _services.enrollments.show(widget.enrollmentId))..load();

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _upload(EnrollmentModel e) async {
    await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => PaymentUploadScreen(enrollment: e)));
    _provider.load(silent: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBars.basic('Detail pendaftaran'),
      body: ChangeNotifierProvider<AsyncProvider<EnrollmentModel>>.value(
        value: _provider,
        child: Consumer<AsyncProvider<EnrollmentModel>>(
          builder: (context, p, _) {
            final e = p.data;
            if (e == null) return p.error != null ? ErrorState(message: p.error!, onRetry: p.load) : const ListSkeleton(count: 3);
            return RefreshIndicator(
              color: AppColors.indigo,
              onRefresh: () => p.load(silent: true),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(e.classModel?.name ?? 'Kelas', style: AppText.section)),
                            StatusBadge(Status.enrollment(e.status)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        InfoRow(icon: Icons.payments_outlined, text: 'Biaya ${Fmt.rupiah(e.classModel?.fee)}'),
                        const SizedBox(height: 4),
                        InfoRow(icon: Icons.event_outlined, text: 'Mendaftar ${Fmt.date(e.createdAt)}'),
                        if (e.canUploadProof) ...[
                          const SizedBox(height: 14),
                          AppButton(label: 'Unggah bukti pembayaran', icon: Icons.upload_file_outlined, onPressed: () => _upload(e)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SectionHeader(title: 'Riwayat pembayaran'),
                  const SizedBox(height: 8),
                  if (e.payments.isEmpty) const AppCard(child: Text('Belum ada bukti pembayaran yang diunggah.', style: AppText.bodyMuted)),
                  for (var i = 0; i < e.payments.length; i++) ...[
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(Fmt.rupiah(e.payments[i].amount), style: AppText.section)),
                              StatusBadge(Status.payment(e.payments[i].status)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text('${e.payments[i].bankName} • ${e.payments[i].senderName}', style: AppText.caption),
                          Text('Diunggah ${Fmt.dateTime(e.payments[i].createdAt)}', style: AppText.caption),
                          if (e.payments[i].note != null && e.payments[i].note!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: e.payments[i].status == 'ditolak' ? AppColors.errorSoft : AppColors.slateSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Text('Catatan admin: ${e.payments[i].note}', style: AppText.body.copyWith(fontSize: 13)),
                              ),
                            ),
                          ],
                          if (i == 0 && e.payments[i].proofUrl != null) ...[
                            const SizedBox(height: 12),
                            ProofViewer(url: e.payments[i].proofUrl!),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
