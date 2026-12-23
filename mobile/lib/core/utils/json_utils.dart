/// Pembaca JSON yang toleran terhadap tipe (angka dari Laravel bisa berupa int, double, atau string).
class Json {
  static int? intOf(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse('$v');
  }

  static double? doubleOf(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse('$v');
  }

  static bool boolOf(dynamic v, [bool fallback = false]) {
    if (v == null) return fallback;
    return v == true || v == 1 || v == '1' || v == 'true';
  }

  static String? str(dynamic v) => v?.toString();

  static DateTime? date(dynamic v) {
    if (v == null) return null;
    return DateTime.tryParse('$v')?.toLocal();
  }

  static Map<String, dynamic>? map(dynamic v) => v is Map ? Map<String, dynamic>.from(v) : null;

  static List<Map<String, dynamic>> list(dynamic v) {
    if (v is! List) return const [];
    return v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }
}
