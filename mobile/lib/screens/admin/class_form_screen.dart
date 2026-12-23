import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/validators.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_text_field.dart';
import 'package:bimbingan_online/core/widgets/pick_sheet.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/models/class_model.dart';
import 'package:bimbingan_online/models/user_model.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// F03: tambah atau ubah kelas bimbingan (admin).
class ClassFormScreen extends StatefulWidget {
  const ClassFormScreen({super.key, this.existing});

  final ClassModel? existing;

  @override
  State<ClassFormScreen> createState() => _ClassFormScreenState();
}

class _ClassFormScreenState extends State<ClassFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(text: widget.existing?.name ?? '');
  late final TextEditingController _subject = TextEditingController(text: widget.existing?.subject ?? '');
  late final TextEditingController _description = TextEditingController(text: widget.existing?.description ?? '');
  late final TextEditingController _schedule = TextEditingController(text: widget.existing?.schedule ?? '');
  late final TextEditingController _quota = TextEditingController(text: (widget.existing?.quota ?? 20).toString());
  late final TextEditingController _fee = TextEditingController(text: (widget.existing?.fee ?? 0).round().toString());
  late final TextEditingController _tutorText = TextEditingController(text: widget.existing?.tutorName ?? '');
  late String _level = widget.existing?.level ?? 'SMP';
  late bool _active = widget.existing?.isActive ?? true;
  late int? _tutorId = widget.existing?.tutorId;
  List<UserModel> _tutors = const [];
  bool _saving = false;

  static const _levels = ['SD', 'SMP', 'SMA', 'Umum'];

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _loadTutors();
  }

  @override
  void dispose() {
    _name.dispose();
    _subject.dispose();
    _description.dispose();
    _schedule.dispose();
    _quota.dispose();
    _fee.dispose();
    _tutorText.dispose();
    super.dispose();
  }

  Future<void> _loadTutors() async {
    try {
      final list = await context.read<AppServices>().users.list(role: 'tutor');
      if (mounted) setState(() => _tutors = list.where((u) => u.isActive).toList());
    } catch (e) {
      if (mounted) Toast.error(context, e);
    }
  }

  Future<void> _pickTutor() async {
    final picked = await PickSheet.show<UserModel>(
      context,
      title: 'Pilih tutor pengampu',
      items: _tutors,
      labelOf: (u) => u.name,
      subtitleOf: (u) => u.email,
    );
    if (picked == null) return;
    setState(() {
      _tutorId = picked.id;
      _tutorText.text = picked.name;
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final api = context.read<AppServices>().classes;
    final body = <String, dynamic>{
      'name': _name.text.trim(),
      'subject': _subject.text.trim(),
      'level': _level,
      'description': _description.text.trim().isEmpty ? null : _description.text.trim(),
      'tutor_id': _tutorId,
      'schedule': _schedule.text.trim().isEmpty ? null : _schedule.text.trim(),
      'quota': int.parse(_quota.text.trim()),
      'fee': double.parse(_fee.text.trim()),
      'is_active': _active,
    };
    try {
      if (_editing) {
        await api.update(widget.existing!.id, body);
      } else {
        await api.create(body);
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
    return Scaffold(
      appBar: AppBars.basic(_editing ? 'Ubah kelas' : 'Tambah kelas'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextField(controller: _name, label: 'Nama kelas', hint: 'Contoh: Matematika SMP Kelas 8', validator: (v) => Validators.required(v, 'Nama kelas')),
                const SizedBox(height: 14),
                AppTextField(controller: _subject, label: 'Mata pelajaran', validator: (v) => Validators.required(v, 'Mata pelajaran')),
                const SizedBox(height: 14),
                const Text('Jenjang', style: AppText.label),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final l in _levels)
                      ChoiceChip(label: Text(l), selected: _level == l, selectedColor: AppColors.indigoSoft, onSelected: (_) => setState(() => _level = l)),
                  ],
                ),
                const SizedBox(height: 14),
                AppTextField(controller: _description, label: 'Deskripsi (opsional)', maxLines: 4),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _tutorText,
                  label: 'Tutor pengampu',
                  hint: 'Pilih tutor',
                  readOnly: true,
                  prefixIcon: Icons.person_outline_rounded,
                  onTap: _pickTutor,
                  validator: (_) => _tutorId == null ? 'Pilih tutor pengampu' : null,
                ),
                const SizedBox(height: 14),
                AppTextField(controller: _schedule, label: 'Jadwal', hint: 'Contoh: Senin dan Rabu 16.00 sampai 17.30', prefixIcon: Icons.schedule_rounded),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(controller: _quota, label: 'Kuota', keyboardType: TextInputType.number, validator: (v) => Validators.number(v, label: 'Kuota', min: 1, max: 1000)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(controller: _fee, label: 'Biaya (Rp)', keyboardType: TextInputType.number, validator: (v) => Validators.number(v, label: 'Biaya', min: 0)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _active,
                  onChanged: (v) => setState(() => _active = v),
                  activeColor: AppColors.indigo,
                  title: const Text('Kelas aktif', style: AppText.label),
                  subtitle: const Text('Kelas nonaktif tidak tampil di katalog siswa.', style: AppText.caption),
                ),
                const SizedBox(height: 16),
                AppButton(label: _editing ? 'Simpan perubahan' : 'Simpan kelas', loading: _saving, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
