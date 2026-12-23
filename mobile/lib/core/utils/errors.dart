import 'package:bimbingan_online/core/network/api_exception.dart';

class Errors {
  /// Teks galat yang aman ditampilkan ke pengguna.
  static String text(Object error) {
    if (error is ApiException) return error.message;
    if (error is StateError) return error.message;
    final s = '$error';
    return s.length > 160 ? 'Terjadi kesalahan. Coba lagi.' : s;
  }
}
