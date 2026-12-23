import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/async_view.dart';
import 'package:bimbingan_online/features/notifications/notification_router.dart';
import 'package:bimbingan_online/models/notification_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/providers/notification_provider.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final AppServices _services = context.read<AppServices>();
  late final NotificationProvider _badge = context.read<NotificationProvider>();
  late final AsyncProvider<List<NotificationModel>> _provider =
      AsyncProvider<List<NotificationModel>>(() => _services.notifications.list())..load();

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _open(NotificationModel n) async {
    if (!n.isRead) {
      try {
        await _services.notifications.markRead(n.id);
        await _provider.load(silent: true);
        await _badge.refreshUnread();
      } catch (_) {
        // gagal menandai dibaca tidak boleh menghalangi pembukaan halaman
      }
    }
    NotificationRouter.open({...n.data, 'type': n.type});
  }

  Future<void> _readAll() async {
    await _services.notifications.markAllRead();
    await _provider.load(silent: true);
    await _badge.refreshUnread();
  }

  IconData _icon(String type) => switch (type) {
        'announcement' => Icons.campaign_outlined,
        'assignment' || 'deadline' => Icons.assignment_outlined,
        'grade' => Icons.grade_outlined,
        'submission' => Icons.upload_file_outlined,
        'material' => Icons.menu_book_outlined,
        'session' => Icons.event_outlined,
        'payment' || 'payment_result' => Icons.receipt_long_outlined,
        _ => Icons.notifications_none_rounded,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBars.basic('Notifikasi', actions: [
        TextButton(onPressed: _readAll, child: const Text('Tandai semua dibaca')),
      ]),
      body: AsyncView<List<NotificationModel>>(
        provider: _provider,
        isEmpty: (items) => items.isEmpty,
        emptyIcon: Icons.notifications_off_outlined,
        emptyTitle: 'Belum ada notifikasi',
        emptyMessage: 'Pemberitahuan tentang pembayaran, tugas, nilai, dan pengumuman akan muncul di sini.',
        builder: (context, items) => ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final n = items[i];
            return AppCard(
              onTap: () => _open(n),
              color: n.isRead ? AppColors.surface : const Color(0xFFF5F6FF),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(color: AppColors.indigoSoft, borderRadius: BorderRadius.circular(10)),
                    child: Padding(padding: const EdgeInsets.all(8), child: Icon(_icon(n.type), size: 20, color: AppColors.indigo)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(n.title, style: AppText.label.copyWith(fontSize: 14, fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w600)),
                        if (n.body != null && n.body!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(n.body!, style: AppText.bodyMuted.copyWith(fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
                        ],
                        const SizedBox(height: 6),
                        Text(Fmt.relative(n.createdAt), style: AppText.caption),
                      ],
                    ),
                  ),
                  if (!n.isRead)
                    const Padding(
                      padding: EdgeInsets.only(top: 6, left: 8),
                      child: CircleAvatar(radius: 4, backgroundColor: AppColors.indigo),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
