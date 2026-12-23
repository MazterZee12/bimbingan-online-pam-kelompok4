import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/validators.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_text_field.dart';
import 'package:bimbingan_online/core/widgets/pick_sheet.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/models/announcement_model.dart';
import 'package:bimbingan_online/models/class_model.dart';
import 'package:bimbingan_online/providers/auth_provider.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AnnouncementFormScreen extends StatefulWidget {
  const AnnouncementFormScreen({super.key, this.existing, this.classId});

  final AnnouncementModel? existing;
  final int? classId;

  @override
  State<AnnouncementFormScreen> createState() => _AnnouncementFormScreenState();
}

class _AnnouncementFormScreenState extends State<AnnouncementFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(text: widget.existing?.title ?? '');
  late final TextEditingController _body = TextEditingController(text: widget.existing?.body ?? '');
  final TextEditingController _classText = TextEditingController();
  bool _general = false;
  bool _isAdmin = false;
  ClassModel? _class;
  List<ClassModel> _classes = const [];
  bool _saving = false;

  bool get _editing => widget.existing != null;
  bool get _fixedClass => widget.classId != null;

  @override
  void initState() {
    super.initState();
    _isAdmin = context.read<AuthProvider>().user?.isAdmin ?? false;
    _general = _isAdmin && !_fixedClass;
    if (!_editing && !_fixedClass) _loadClasses();
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _classText.dispose();
    super.dispose();
  }

  Future<void> _loadClasses() async {
    try {
      final list = await context.read<AppServices>().classes.list();
      if (mounted) setState(() => _classes = list);
    } catch (e) {
      if (mounted) Toast.error(context, e);
    }
  }

  Future<void> _pickClass() async {
    final picked = await PickSheet.show<ClassModel>(
      context,
      title: 'Pilih kelas tujuan',
      items: _classes,
      labelOf: (c) => c.name,
      subtitleOf: (c) => '${c.subject} • ${c.level}',
      selected: _class,
    );
    if (picked == null) return;
    setState(() {
      _class = picked;
      _classText.text = picked.name;
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final api = context.read<AppServices>().announcements;
    try {
      if (_editing) {
        await api.update(widget.existing!.id, title: _title.text.trim(), body: _body.text.trim());
      } else {
        final classId = widget.classId ?? (_general ? null : _class?.id);
        await api.create(title: _title.text.trim(), body: _body.text.trim(), classId: classId);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) Toast.error(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final showScope = !_editing && !_fixedClass;
    return Scaffold(
      appBar: AppBars.basic(_editing ? 'Ubah pengumuman' : 'Buat pengumuman'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showScope && _isAdmin) ...[
                  const Text('Tujuan pengumuman', style: AppText.label),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Umum (semua pengguna)'),
                        selected: _general,
                        selectedColor: AppColors.indigoSoft,
                        onSelected: (_) => setState(() => _general = true),
                      ),
                      ChoiceChip(
                        label: const Text('Kelas tertentu'),
                        selected: !_general,
                        selectedColor: AppColors.indigoSoft,
                        onSelected: (_) => setState(() => _general = false),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
                if (showScope && !_general) ...[
                  AppTextField(
                    controller: _classText,
                    label: 'Kelas tujuan',
                    hint: 'Pilih kelas',
                    readOnly: true,
                    prefixIcon: Icons.menu_book_outlined,
                    onTap: _pickClass,
                    validator: (_) => _class == null ? 'Pilih kelas tujuan' : null,
                  ),
                  const SizedBox(height: 14),
                ],
                if (_fixedClass && !_editing)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 14),
                    child: Text('Pengumuman ini akan dikirim ke peserta kelas yang sedang dibuka.', style: AppText.bodyMuted),
                  ),
                if (_editing)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 14),
                    child: Text('Tujuan pengumuman tidak dapat diubah setelah dibuat.', style: AppText.bodyMuted),
                  ),
                AppTextField(controller: _title, label: 'Judul', validator: (v) => Validators.required(v, 'Judul')),
                const SizedBox(height: 14),
                AppTextField(controller: _body, label: 'Isi pengumuman', maxLines: 6, validator: (v) => Validators.required(v, 'Isi pengumuman')),
                const SizedBox(height: 24),
                AppButton(label: _editing ? 'Simpan perubahan' : 'Kirim pengumuman', loading: _saving, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
