class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.code, this.errors = const {}});

  factory ApiException.fromResponse(int statusCode, Map<String, dynamic>? json) {
    var message = json?['message'] is String ? json!['message'] as String : _defaultMessage(statusCode);
    final errors = <String, String>{};
    final raw = json?['errors'];
    if (raw is Map) {
      raw.forEach((key, value) {
        if (value is List && value.isNotEmpty) errors['$key'] = '${value.first}';
      });
    }
    if (errors.isNotEmpty) message = errors.values.first;
    return ApiException(message, statusCode: statusCode, code: json?['code'] as String?, errors: errors);
  }

  final String message;
  final int? statusCode;
  final String? code;
  final Map<String, String> errors;

  /// Tidak ada kode status berarti gagal terhubung (offline atau server mati).
  bool get isNetwork => statusCode == null;

  static String _defaultMessage(int status) {
    if (status == 401) return 'Sesi berakhir. Silakan masuk kembali.';
    if (status == 403) return 'Anda tidak memiliki akses.';
    if (status == 404) return 'Data tidak ditemukan.';
    if (status == 409) return 'Terjadi konflik data.';
    if (status == 422) return 'Data yang dikirim tidak valid.';
    if (status >= 500) return 'Terjadi gangguan pada server.';
    return 'Terjadi kesalahan.';
  }

  @override
  String toString() => message;
}
