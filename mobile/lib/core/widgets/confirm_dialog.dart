import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:bimbingan_online/core/widgets/app_text_field.dart';
import 'package:flutter/material.dart';

class ConfirmDialog {
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Ya',
    bool danger = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: AppText.section),
        content: Text(message, style: AppText.bodyMuted),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel, style: TextStyle(color: danger ? AppColors.error : AppColors.indigo)),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

/// Dialog satu kolom teks, misalnya alasan penolakan pembayaran.
class PromptDialog {
  static Future<String?> show(
    BuildContext context, {
    required String title,
    required String label,
    String confirmLabel = 'Kirim',
    String? hint,
    bool required = true,
  }) {
    return showDialog<String>(
      context: context,
      builder: (ctx) => _PromptBody(title: title, label: label, confirmLabel: confirmLabel, hint: hint, required: required),
    );
  }
}

class _PromptBody extends StatefulWidget {
  const _PromptBody({required this.title, required this.label, required this.confirmLabel, required this.required, this.hint});

  final String title;
  final String label;
  final String confirmLabel;
  final String? hint;
  final bool required;

  @override
  State<_PromptBody> createState() => _PromptBodyState();
}

class _PromptBodyState extends State<_PromptBody> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (widget.required && text.isEmpty) {
      setState(() => _error = '${widget.label} wajib diisi');
      return;
    }
    Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(widget.title, style: AppText.section),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(controller: _controller, label: widget.label, hint: widget.hint, maxLines: 3),
          if (_error != null) ...[
            const SizedBox(height: 6),
            Text(_error!, style: AppText.caption.copyWith(color: AppColors.error)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
        ),
        TextButton(onPressed: _submit, child: Text(widget.confirmLabel)),
      ],
    );
  }
}
