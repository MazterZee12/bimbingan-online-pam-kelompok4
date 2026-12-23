import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/validators.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_text_field.dart';
import 'package:bimbingan_online/core/widgets/date_time_picker.dart';
import 'package:bimbingan_online/core/widgets/file_field.dart';
import 'package:bimbingan_online/core/widgets/file_pick.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/models/assignment_model.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AssignmentFormScreen extends StatefulWidget {
  const AssignmentFormScreen({super.key, required this.classId, this.existing});

  final int classId;
  final AssignmentModel? existing;

  @override
  State<AssignmentFormScreen> createState() => _AssignmentFormScreenState();
}

class _AssignmentFormScreenState extends State<AssignmentFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(text: widget.existing?.title ?? '');
  late final TextEditingController _instruction = TextEditingController(text: widget.existing?.instruction ?? '');
  late final TextEditingController _weight = TextEditingController(
    text: widget.existing == null ? '10' : widget.existing!.weight.toStringAsFixed(0),
  );
  late final TextEditingController _deadlineText = TextEditingController(
    text: widget.existing?.deadline == null ? '' : Fmt.dateTime(widget.existing!.deadline),
  );
  late DateTime? _deadline = widget.existing?.deadline;
  LocalFile? _file;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _instruction.dispose();
    _weight.dispose();
    _deadlineText.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final picked = await DateTimePicker.pick(context, initial: _deadline ?? DateTime.now().add(const Duration(days: 7)));
    if (picked == null) return;
    setState(() {
      _deadline = picked;
      _deadlineText.text = Fmt.dateTime(picked);
    });
  }

  Future<void> _pickFile() async {
    final picked = await FilePick.document();
    if (picked != null) setState(() => _file = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final api = context.read<AppServices>().assignments;
    final weight = double.parse(_weight.text.trim());
    try {
      if (widget.existing == null) {
        await api.create(widget.classId, title: _title.text.trim(), instruction: _instruction.text.trim(), deadline: _deadline!, weight: weight, attachmentPath: _file?.path);
      } else {
        await api.update(widget.existing!.id, title: _title.text.trim(), instruction: _instruction.text.trim(), deadline: _deadline!, weight: weight, attachmentPath: _file?.path);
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
    final editing = widget.existing != null;
    return Scaffold(
      appBar: AppBars.basic(editing ? 'Ubah tugas' : 'Buat tugas'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextField(controller: _title, label: 'Judul tugas', hint: 'Contoh: Latihan Soal Bab 2', validator: (v) => Validators.required(v, 'Judul')),
                const SizedBox(height: 14),
                AppTextField(controller: _instruction, label: 'Instruksi (opsional)', maxLines: 5),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _deadlineText,
                  label: 'Tenggat pengumpulan',
                  hint: 'Pilih tanggal dan jam',
                  readOnly: true,
                  prefixIcon: Icons.event_outlined,
                  onTap: _pickDeadline,
                  validator: (v) => (v == null || v.isEmpty) ? 'Tenggat wajib diisi' : null,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _weight,
                  label: 'Bobot nilai (0 sampai 100)',
                  keyboardType: TextInputType.number,
                  prefixIcon: Icons.flag_outlined,
                  validator: (v) => Validators.number(v, label: 'Bobot', min: 0, max: 100),
                ),
                const SizedBox(height: 4),
                Text('Nilai akhir dihitung dari bobot tugas yang sudah dinilai.', style: AppText.caption.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 14),
                FileField(
                  label: 'Lampiran (opsional)',
                  file: _file,
                  existingName: widget.existing?.attachmentName,
                  onPick: _pickFile,
                  onClear: () => setState(() => _file = null),
                ),
                const SizedBox(height: 24),
                AppButton(label: editing ? 'Simpan perubahan' : 'Buat tugas', loading: _saving, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
