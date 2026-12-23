import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/widgets/confirm_dialog.dart';
import 'package:bimbingan_online/core/widgets/state_views.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/features/forum/forum_service.dart';
import 'package:bimbingan_online/providers/auth_provider.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// F16: forum diskusi kelas secara real-time (Cloud Firestore).
class ForumBody extends StatefulWidget {
  const ForumBody({super.key, required this.classId});

  final int classId;

  @override
  State<ForumBody> createState() => _ForumBodyState();
}

class _ForumBodyState extends State<ForumBody> {
  final ForumService _service = ForumService();
  final TextEditingController _input = TextEditingController();
  late final Stream<List<ForumMessage>> _stream = _service.watch(widget.classId);
  bool _sending = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  String _friendly(Object e) {
    if (e is FirebaseException && e.code == 'permission-denied') {
      return 'Anda belum terdaftar sebagai anggota forum kelas ini. Minta admin menyinkronkan anggota forum.';
    }
    return 'Forum tidak dapat diakses saat ini. Periksa koneksi internet.';
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    final user = context.read<AuthProvider>().user;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (text.isEmpty || user == null || uid == null) return;
    setState(() => _sending = true);
    try {
      await _service.send(classId: widget.classId, senderId: uid, senderName: user.name, senderRole: user.role, text: text);
      _input.clear();
    } catch (e) {
      if (mounted) Toast.show(context, _friendly(e));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _delete(ForumMessage m) async {
    final ok = await ConfirmDialog.show(context, title: 'Hapus pesan?', message: 'Pesan ini akan dihapus untuk semua anggota kelas.', confirmLabel: 'Hapus', danger: true);
    if (!ok) return;
    try {
      await _service.delete(widget.classId, m.id);
    } catch (e) {
      if (mounted) Toast.show(context, _friendly(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Column(
      children: [
        Expanded(
          child: StreamBuilder<List<ForumMessage>>(
            stream: _stream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return EmptyState(icon: Icons.lock_outline, title: 'Forum belum dapat dibuka', message: _friendly(snapshot.error!));
              }
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: AppColors.indigo));
              final messages = snapshot.data!;
              if (messages.isEmpty) {
                return const EmptyState(
                  icon: Icons.forum_outlined,
                  title: 'Belum ada diskusi',
                  message: 'Mulai percakapan dengan teman sekelas dan tutor.',
                );
              }
              return ListView.builder(
                reverse: true,
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (_, i) {
                  final m = messages[i];
                  final mine = m.senderId == uid;
                  final canDelete = mine || (user?.isTutor ?? false);
                  return _Bubble(message: m, mine: mine, onLongPress: canDelete ? () => _delete(m) : null);
                },
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.border))),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    maxLength: 2000,
                    minLines: 1,
                    maxLines: 4,
                    style: AppText.body,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: 'Tulis pesan',
                      hintStyle: AppText.bodyMuted,
                      counterText: '',
                      filled: true,
                      fillColor: AppColors.background,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: AppColors.border)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: AppColors.border)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: AppColors.indigo)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _sending ? null : _send,
                  style: IconButton.styleFrom(backgroundColor: AppColors.indigo, foregroundColor: Colors.white),
                  icon: _sending
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.send_rounded, size: 20),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.mine, this.onLongPress});

  final ForumMessage message;
  final bool mine;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.of(context).size.width * 0.78;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Container(
          constraints: BoxConstraints(maxWidth: maxWidth),
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: mine ? AppColors.indigo : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: mine ? null : Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!mine)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    message.senderRole == 'tutor' ? '${message.senderName} (Tutor)' : message.senderName,
                    style: AppText.caption.copyWith(color: AppColors.indigo, fontWeight: FontWeight.w600),
                  ),
                ),
              Text(message.text, style: AppText.body.copyWith(color: mine ? Colors.white : AppColors.textPrimary)),
              const SizedBox(height: 4),
              Text(
                Fmt.time(message.createdAt),
                style: AppText.caption.copyWith(fontSize: 11, color: mine ? AppColors.onNavyMuted : AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
