class AppConfig {
  /// Ubah saat menjalankan: flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );

  static const Duration timeout = Duration(seconds: 30);
  static const Duration uploadTimeout = Duration(minutes: 2);

  /// Teks petunjuk pembayaran di layar unggah bukti. Ganti dengan nomor rekening sebenarnya.
  static const String paymentInstruction =
      'Transfer sesuai biaya kelas ke rekening yang ditentukan pengelola bimbingan, lalu unggah bukti transfer di bawah. '
      'Ubah teks ini di AppConfig.paymentInstruction dengan nomor rekening yang sebenarnya.';
}
