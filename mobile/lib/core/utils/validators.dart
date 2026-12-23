class Validators {
  static String? required(String? v, [String label = 'Kolom ini']) {
    if (v == null || v.trim().isEmpty) return '$label wajib diisi';
    return null;
  }

  static String? email(String? v) {
    final text = v?.trim() ?? '';
    if (text.isEmpty) return 'Email wajib diisi';
    final ok = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text);
    return ok ? null : 'Format email tidak valid';
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Kata sandi wajib diisi';
    if (v.length < 6) return 'Kata sandi minimal 6 karakter';
    return null;
  }

  static String? number(String? v, {String label = 'Nilai', double? min, double? max}) {
    final text = v?.trim() ?? '';
    if (text.isEmpty) return '$label wajib diisi';
    final n = double.tryParse(text);
    if (n == null) return '$label harus berupa angka';
    if (min != null && n < min) return '$label minimal ${min.toStringAsFixed(0)}';
    if (max != null && n > max) return '$label maksimal ${max.toStringAsFixed(0)}';
    return null;
  }
}
