/// Pemformat tanggal, waktu, dan rupiah berbahasa Indonesia tanpa paket tambahan.
class Fmt {
  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  static const _days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String date(DateTime? d) => d == null ? 'Belum ada' : '${d.day} ${_months[d.month - 1]} ${d.year}';

  static String time(DateTime d) => '${_two(d.hour)}.${_two(d.minute)}';

  static String dateTime(DateTime? d) => d == null ? 'Belum ada' : '${date(d)}, ${time(d)}';

  static String dayDate(DateTime d) => '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]} ${d.year}';

  static String dayName(DateTime d) => _days[d.weekday - 1];

  static String dayShort(DateTime d) => _days[d.weekday - 1].substring(0, 3);

  static String monthYear(DateTime d) => '${_months[d.month - 1]} ${d.year}';

  static String rupiah(num? v) {
    if (v == null || v == 0) return 'Gratis';
    final s = v.round().toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return 'Rp $b';
  }

  static String score(double? v) {
    if (v == null) return 'Belum dinilai';
    return v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  }

  static String relative(DateTime? d) {
    if (d == null) return '';
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    return date(d);
  }

  static String greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat pagi';
    if (h < 15) return 'Selamat siang';
    if (h < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  /// Waktu yang dikirim ke backend selalu UTC (berakhiran Z).
  static String apiTime(DateTime d) => d.toUtc().toIso8601String();

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'.toUpperCase();
  }

  static bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
}
