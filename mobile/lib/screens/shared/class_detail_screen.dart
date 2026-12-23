import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/status.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_card.dart';
import 'package:bimbingan_online/core/widgets/confirm_dialog.dart';
import 'package:bimbingan_online/core/widgets/info_row.dart';
import 'package:bimbingan_online/core/widgets/state_views.dart';
import 'package:bimbingan_online/core/widgets/status_badge.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/features/forum/forum_body.dart';
import 'package:bimbingan_online/models/class_model.dart';
import 'package:bimbingan_online/models/enrollment_model.dart';
import 'package:bimbingan_online/models/user_model.dart';
import 'package:bimbingan_online/providers/async_provider.dart';
import 'package:bimbingan_online/providers/auth_provider.dart';
import 'package:bimbingan_online/screens/admin/class_form_screen.dart';
import 'package:bimbingan_online/screens/shared/announcements_screen.dart';
import 'package:bimbingan_online/screens/shared/assignments_tab.dart';
import 'package:bimbingan_online/screens/shared/materials_tab.dart';
import 'package:bimbingan_online/screens/shared/recap_screen.dart';
import 'package:bimbingan_online/screens/shared/schedule_screen.dart';
import 'package:bimbingan_online/screens/shared/students_tab.dart';
import 'package:bimbingan_online/screens/student/enrollment_detail_screen.dart';
import 'package:bimbingan_online/screens/student/payment_upload_screen.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Detail kelas untuk semua role. Tab yang tampil mengikuti role dan status keanggotaan.
class ClassDetailScreen extends StatefulWidget {
  const ClassDetailScreen({super.key, required this.classId});

  final int classId;

  @override
  State<ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends State<ClassDetailScreen> {
  late final AppServices _services = context.read<AppServices>();
  late final AsyncProvider<ClassModel> _provider =
      AsyncProvider<ClassModel>(() => _services.classes.show(widget.classId))..load();

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _edit(ClassModel model) async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => ClassFormScreen(existing: model)));
    if (changed == true) _provider.load(silent: true);
  }

  Future<void> _delete(ClassModel model) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Hapus kelas?',
      message: 'Kelas "${model.name}" akan dihapus permanen.',
      confirmLabel: 'Hapus',
      danger: true,
    );
    if (!ok) return;
    try {
      await _services.classes.delete(model.id);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) Toast.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox.shrink();

    return ChangeNotifierProvider<AsyncProvider<ClassModel>>.value(
      value: _provider,
      child: Consumer<AsyncProvider<ClassModel>>(
        builder: (context, p, _) {
          final model = p.data;
          return Scaffold(
            appBar: AppBars.basic(
              model?.name ?? 'Detail kelas',
              actions: [
                if (user.isAdmin && model != null)
                  PopupMenuButton<String>(
                    onSelected: (v) => v == 'edit' ? _edit(model) : _delete(model),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Ubah kelas')),
                      PopupMenuItem(value: 'delete', child: Text('Hapus kelas')),
                    ],
                  ),
              ],
            ),
            body: model == null
                ? (p.error != null ? ErrorState(message: p.error!, onRetry: p.load) : const ListSkeleton(count: 3))
                : _ClassBody(model: model, user: user, onChanged: () => p.load(silent: true)),
          );
        },
      ),
    );
  }
}

class _TabSpec {
  const _TabSpec(this.label, this.page);

  final String label;
  final Widget page;
}

class _ClassBody extends StatelessWidget {
  const _ClassBody({required this.model, required this.user, required this.onChanged});

  final ClassModel model;
  final UserModel user;
  final VoidCallback onChanged;

  List<_TabSpec>? _tabs() {
    final students = _TabSpec('Siswa', StudentsTab(classId: model.id));
    if (user.isAdmin) return [students];

    final materials = _TabSpec('Materi', MaterialsTab(classId: model.id, className: model.name, canManage: user.isTutor));
    final assignments = _TabSpec('Tugas', AssignmentsTab(classId: model.id, className: model.name, canManage: user.isTutor));
    final announcements = _TabSpec('Pengumuman', AnnouncementsView(classId: model.id, canManage: user.isTutor));
    final schedule = _TabSpec('Jadwal', ScheduleBody(classId: model.id, canManage: user.isTutor));
    final forum = _TabSpec('Forum', ForumBody(classId: model.id));
    final recap = _TabSpec('Nilai', RecapBody(classId: model.id));

    if (user.isTutor) return [students, materials, assignments, announcements, schedule, forum, recap];
    if (model.joined) return [materials, assignments, announcements, schedule, forum, recap];
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _tabs();
    final header = Padding(
      padding: const EdgeInsets.all(16),
      child: _ClassHeader(model: model, showActive: user.isAdmin),
    );

    if (tabs == null) {
      return RefreshIndicator(
        color: AppColors.indigo,
        onRefresh: () async => onChanged(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            header,
            if (model.description != null && model.description!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Tentang kelas', style: AppText.section),
                      const SizedBox(height: 8),
                      Text(model.description!, style: AppText.bodyMuted),
                    ],
                  ),
                ),
              ),
            Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), child: _JoinPanel(model: model, onChanged: onChanged)),
          ],
        ),
      );
    }

    return DefaultTabController(
      length: tabs.length,
      child: Column(
        children: [
          header,
          TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: AppColors.indigo,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.indigo,
            labelStyle: AppText.label.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
            unselectedLabelStyle: AppText.label.copyWith(fontSize: 14),
            tabs: [for (final t in tabs) Tab(text: t.label)],
          ),
          const Divider(height: 1, color: AppColors.border),
          Expanded(child: TabBarView(children: [for (final t in tabs) t.page])),
        ],
      ),
    );
  }
}

class _ClassHeader extends StatelessWidget {
  const _ClassHeader({required this.model, required this.showActive});

  final ClassModel model;
  final bool showActive;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('${model.subject} • ${model.level}', style: AppText.label.copyWith(color: AppColors.indigo))),
              if (showActive) StatusBadge(Status.classActive(model.isActive)),
            ],
          ),
          const SizedBox(height: 8),
          if (model.tutorName != null) InfoRow(icon: Icons.person_outline_rounded, text: 'Tutor: ${model.tutorName}'),
          if (model.schedule != null && model.schedule!.isNotEmpty) ...[
            const SizedBox(height: 4),
            InfoRow(icon: Icons.schedule_rounded, text: model.schedule!),
          ],
          const SizedBox(height: 4),
          InfoRow(icon: Icons.payments_outlined, text: '${Fmt.rupiah(model.fee)} • ${model.seatsTaken} dari ${model.quota} kursi terisi'),
        ],
      ),
    );
  }
}

/// Panel ajakan untuk siswa yang belum menjadi peserta aktif.
class _JoinPanel extends StatelessWidget {
  const _JoinPanel({required this.model, required this.onChanged});

  final ClassModel model;
  final VoidCallback onChanged;

  EnrollmentModel get _enrollment => EnrollmentModel(
        id: model.myEnrollmentId ?? 0,
        classId: model.id,
        status: model.myEnrollmentStatus ?? '',
        classModel: model,
      );

  Future<void> _enroll(BuildContext context) async {
    final services = context.read<AppServices>();
    final ok = await ConfirmDialog.show(
      context,
      title: 'Daftar kelas ini?',
      message: 'Biaya kelas ${Fmt.rupiah(model.fee)}. Setelah mendaftar, unggah bukti transfer agar admin dapat memverifikasi.',
      confirmLabel: 'Daftar',
    );
    if (!ok || !context.mounted) return;
    try {
      final enrollment = await services.enrollments.enroll(model.id);
      if (!context.mounted) return;
      if (enrollment.canUploadProof) {
        await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => PaymentUploadScreen(enrollment: enrollment)));
      } else if (context.mounted) {
        Toast.show(context, 'Pendaftaran berhasil. Kelas sudah aktif.');
      }
      onChanged();
    } catch (e) {
      if (context.mounted) Toast.error(context, e);
    }
  }

  Future<void> _upload(BuildContext context) async {
    await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => PaymentUploadScreen(enrollment: _enrollment)));
    onChanged();
  }

  Future<void> _detail(BuildContext context) async {
    await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => EnrollmentDetailScreen(enrollmentId: model.myEnrollmentId ?? 0)));
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final status = model.myEnrollmentStatus;
    if (status == null) {
      if (model.isFull) {
        return const AppCard(child: Text('Kuota kelas ini sudah penuh.', style: AppText.bodyMuted));
      }
      return AppButton(label: 'Daftar kelas', icon: Icons.how_to_reg_outlined, onPressed: () => _enroll(context));
    }

    final info = Status.enrollment(status);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: Text('Status pendaftaran', style: AppText.section)),
              StatusBadge(info),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            switch (status) {
              'menunggu_pembayaran' => 'Unggah bukti transfer agar admin dapat memverifikasi pembayaran Anda.',
              'menunggu_verifikasi' => 'Bukti transfer sedang diperiksa admin. Anda akan mendapat notifikasi setelah diverifikasi.',
              'ditolak' => 'Pembayaran ditolak. Lihat alasannya lalu unggah ulang bukti transfer.',
              _ => 'Pendaftaran Anda sedang diproses.',
            },
            style: AppText.bodyMuted,
          ),
          const SizedBox(height: 14),
          if (status == 'menunggu_pembayaran' || status == 'ditolak')
            AppButton(label: 'Unggah bukti pembayaran', icon: Icons.upload_file_outlined, onPressed: () => _upload(context)),
          if (status == 'ditolak') ...[
            const SizedBox(height: 8),
            AppButton(label: 'Lihat alasan penolakan', kind: AppButtonKind.secondary, onPressed: () => _detail(context)),
          ],
          if (status == 'menunggu_verifikasi')
            AppButton(label: 'Lihat status pembayaran', kind: AppButtonKind.secondary, onPressed: () => _detail(context)),
        ],
      ),
    );
  }
}
