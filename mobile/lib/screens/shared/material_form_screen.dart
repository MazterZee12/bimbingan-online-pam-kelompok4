import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/validators.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_text_field.dart';
import 'package:bimbingan_online/core/widgets/file_field.dart';
import 'package:bimbingan_online/core/widgets/file_pick.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/models/material_model.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MaterialFormScreen extends StatefulWidget {
  const MaterialFormScreen({super.key, required this.classId, this.existing});

  final int classId;
  final MaterialModel? existing;

  @override
  State<MaterialFormScreen> createState() => _MaterialFormScreenState();
}

class _MaterialFormScreenState extends State<MaterialFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(text: widget.existing?.title ?? '');
  late final TextEditingController _meeting = TextEditingController(text: widget.existing?.meetingNo?.toString() ?? '');
  late final TextEditingController _description = TextEditingController(text: widget.existing?.description ?? '');
  late final TextEditingController _video = TextEditingController(text: widget.existing?.videoUrl ?? '');
  LocalFile? _file;
  bool _saving = false;
  String? _contentError;

  @override
  void dispose() {
    _title.dispose();
    _meeting.dispose();
    _description.dispose();
    _video.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final picked = await FilePick.document(extensions: const ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx', 'ppt', 'pptx']);
    if (picked != null) setState(() => _file = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final hasVideo = _video.text.trim().isNotEmpty;
    final hasExistingFile = widget.existing?.hasFile ?? false;
    if (_file == null && !hasVideo && !hasExistingFile) {
      setState(() => _contentError = 'Pilih file materi atau isi tautan video.');
      return;
    }
    setState(() {
      _saving = true;
      _contentError = null;
    });
    final api = context.read<AppServices>().materials;
    final meetingNo = int.tryParse(_meeting.text.trim());
    try {
      if (widget.existing == null) {
        await api.create(widget.classId, title: _title.text.trim(), description: _description.text.trim(), meetingNo: meetingNo, videoUrl: _video.text.trim(), filePath: _file?.path);
      } else {
        await api.update(widget.existing!.id, title: _title.text.trim(), description: _description.text.trim(), meetingNo: meetingNo, videoUrl: _video.text.trim(), filePath: _file?.path);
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
      appBar: AppBars.basic(editing ? 'Ubah materi' : 'Tambah materi'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextField(controller: _title, label: 'Judul materi', hint: 'Contoh: Pengantar Aljabar', validator: (v) => Validators.required(v, 'Judul')),
                const SizedBox(height: 14),
                AppTextField(controller: _meeting, label: 'Pertemuan ke (opsional)', hint: '1', keyboardType: TextInputType.number),
                const SizedBox(height: 14),
                AppTextField(controller: _description, label: 'Deskripsi (opsional)', maxLines: 4),
                const SizedBox(height: 14),
                FileField(
                  label: 'File materi (PDF, gambar, dokumen)',
                  file: _file,
                  existingName: widget.existing?.fileName,
                  onPick: _pickFile,
                  onClear: () => setState(() => _file = null),
                ),
                const SizedBox(height: 14),
                AppTextField(controller: _video, label: 'Tautan video (opsional)', hint: 'https://', keyboardType: TextInputType.url, prefixIcon: Icons.link_rounded),
                if (_contentError != null) ...[
                  const SizedBox(height: 8),
                  Text(_contentError!, style: AppText.caption.copyWith(color: AppColors.error)),
                ],
                const SizedBox(height: 24),
                AppButton(label: editing ? 'Simpan perubahan' : 'Simpan materi', loading: _saving, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
