import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/utils/format.dart';
import 'package:bimbingan_online/core/utils/validators.dart';
import 'package:bimbingan_online/core/widgets/app_bars.dart';
import 'package:bimbingan_online/core/widgets/app_button.dart';
import 'package:bimbingan_online/core/widgets/app_text_field.dart';
import 'package:bimbingan_online/core/widgets/confirm_dialog.dart';
import 'package:bimbingan_online/core/widgets/date_time_picker.dart';
import 'package:bimbingan_online/core/widgets/pick_sheet.dart';
import 'package:bimbingan_online/core/widgets/toast.dart';
import 'package:bimbingan_online/features/calendar/calendar_service.dart';
import 'package:bimbingan_online/models/class_model.dart';
import 'package:bimbingan_online/models/session_model.dart';
import 'package:bimbingan_online/services/app_services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// F14: buat atau ubah sesi bimbingan. Saat membuat, event Google Calendar dan tautan Meet dibuat otomatis.
class SessionFormScreen extends StatefulWidget {
  const SessionFormScreen({super.key, this.existing, this.classId});

  final SessionModel? existing;
  final int? classId;

  @override
  State<SessionFormScreen> createState() => _SessionFormScreenState();
}

class _SessionFormScreenState extends State<SessionFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(text: widget.existing?.title ?? '');
  late final TextEditingController _description = TextEditingController(text: widget.existing?.description ?? '');
  late final TextEditingController _meet = TextEditingController(text: widget.existing?.meetLink ?? '');
  late final TextEditingController _startText = TextEditingController(text: widget.existing == null ? '' : Fmt.dateTime(widget.existing!.startsAt));
  late final TextEditingController _endText = TextEditingController(text: widget.existing == null ? '' : Fmt.dateTime(widget.existing!.endsAt));
  final TextEditingController _classText = TextEditingController();
  late DateTime? _start = widget.existing?.startsAt;
  late DateTime? _end = widget.existing?.endsAt;
  ClassModel? _class;
  List<ClassModel> _classes = const [];
  bool _useGoogle = true;
  bool _saving = false;

  bool get _editing => widget.existing != null;
  bool get _needsClassPicker => !_editing && widget.classId == null;

  @override
  void initState() {
    super.initState();
    if (_needsClassPicker) _loadClasses();
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _meet.dispose();
    _startText.dispose();
    _endText.dispose();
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
      title: 'Pilih kelas',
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

  Future<void> _pickStart() async {
    final picked = await DateTimePicker.pick(context, initial: _start ?? DateTime.now().add(const Duration(hours: 1)));
    if (picked == null) return;
    setState(() {
      _start = picked;
      _startText.text = Fmt.dateTime(picked);
      if (_end == null || !_end!.isAfter(picked)) {
        _end = picked.add(const Duration(hours: 1, minutes: 30));
        _endText.text = Fmt.dateTime(_end);
      }
    });
  }

  Future<void> _pickEnd() async {
    final picked = await DateTimePicker.pick(context, initial: _end ?? _start ?? DateTime.now());
    if (picked == null) return;
    setState(() {
      _end = picked;
      _endText.text = Fmt.dateTime(picked);
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (!_end!.isAfter(_start!)) {
      Toast.show(context, 'Waktu selesai harus setelah waktu mulai.');
      return;
    }
    setState(() => _saving = true);
    final services = context.read<AppServices>();
    try {
      final saved = _editing ? await _update(services) : await _create(services, widget.classId ?? _class!.id);
      if (saved && mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) Toast.error(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<bool> _create(AppServices services, int classId) async {
    var meet = _meet.text.trim().isEmpty ? null : _meet.text.trim();
    String? eventId;

    if (_useGoogle) {
      try {
        final students = await services.classes.students(classId);
        final result = await CalendarService().createEvent(
          title: _title.text.trim(),
          description: _description.text.trim(),
          start: _start!,
          end: _end!,
          attendeeEmails: students.map((s) => s.email).toList(),
        );
        eventId = result.eventId;
        meet = result.meetLink ?? meet;
      } on CalendarException catch (e) {
        if (!mounted) return false;
        final go = await ConfirmDialog.show(
          context,
          title: 'Event Google gagal dibuat',
          message: '${e.message}\n\nSimpan jadwal tanpa Google Calendar?',
          confirmLabel: 'Simpan saja',
        );
        if (!go) return false;
      }
    }

    await services.sessions.create(
      classId,
      title: _title.text.trim(),
      description: _description.text.trim(),
      start: _start!,
      end: _end!,
      meetLink: meet,
      googleEventId: eventId,
    );
    return true;
  }

  Future<bool> _update(AppServices services) async {
    final s = widget.existing!;
    final meet = _meet.text.trim().isEmpty ? null : _meet.text.trim();
    await services.sessions.update(
      s.id,
      title: _title.text.trim(),
      description: _description.text.trim(),
      start: _start!,
      end: _end!,
      meetLink: meet,
    );
    if (s.googleEventId != null && s.googleEventId!.isNotEmpty) {
      try {
        await CalendarService().updateEvent(s.googleEventId!, title: _title.text.trim(), description: _description.text.trim(), start: _start!, end: _end!);
      } on CalendarException {
        if (mounted) Toast.show(context, 'Jadwal tersimpan, tetapi event Google Calendar gagal diperbarui.');
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBars.basic(_editing ? 'Ubah sesi' : 'Buat sesi bimbingan'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_needsClassPicker) ...[
                  AppTextField(
                    controller: _classText,
                    label: 'Kelas',
                    hint: 'Pilih kelas',
                    readOnly: true,
                    prefixIcon: Icons.menu_book_outlined,
                    onTap: _pickClass,
                    validator: (_) => _class == null ? 'Pilih kelas' : null,
                  ),
                  const SizedBox(height: 14),
                ],
                AppTextField(controller: _title, label: 'Judul sesi', hint: 'Contoh: Tanya jawab Bab 2', validator: (v) => Validators.required(v, 'Judul')),
                const SizedBox(height: 14),
                AppTextField(controller: _description, label: 'Keterangan (opsional)', maxLines: 3),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _startText,
                  label: 'Mulai',
                  hint: 'Pilih tanggal dan jam',
                  readOnly: true,
                  prefixIcon: Icons.event_outlined,
                  onTap: _pickStart,
                  validator: (v) => (v == null || v.isEmpty) ? 'Waktu mulai wajib diisi' : null,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: _endText,
                  label: 'Selesai',
                  hint: 'Pilih tanggal dan jam',
                  readOnly: true,
                  prefixIcon: Icons.event_available_outlined,
                  onTap: _pickEnd,
                  validator: (v) => (v == null || v.isEmpty) ? 'Waktu selesai wajib diisi' : null,
                ),
                const SizedBox(height: 14),
                if (!_editing)
                  DecoratedBox(
                    decoration: BoxDecoration(color: AppColors.indigoSoft, borderRadius: BorderRadius.circular(12)),
                    child: SwitchListTile(
                      value: _useGoogle,
                      onChanged: (v) => setState(() => _useGoogle = v),
                      activeColor: AppColors.indigo,
                      title: const Text('Buat event Google Calendar dan tautan Meet', style: AppText.label),
                      subtitle: const Text('Siswa kelas ini diundang otomatis. Anda akan diminta masuk dengan akun Google.', style: AppText.caption),
                    ),
                  ),
                if (_editing && (widget.existing?.googleEventId ?? '').isNotEmpty)
                  const Text('Event Google Calendar akan ikut diperbarui.', style: AppText.bodyMuted),
                if (_editing || !_useGoogle) ...[
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _meet,
                    label: 'Tautan Google Meet (opsional)',
                    hint: 'https://meet.google.com/',
                    keyboardType: TextInputType.url,
                    prefixIcon: Icons.link_rounded,
                  ),
                ],
                const SizedBox(height: 24),
                AppButton(label: _editing ? 'Simpan perubahan' : 'Simpan sesi', loading: _saving, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
