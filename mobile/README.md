# Tutoria — Aplikasi mobile Bimbingan Online (Flutter)

Tugas Besar PAM, Kelompok 4. Satu aplikasi untuk tiga role (admin, tutor, siswa) yang memakai backend Laravel dan Firebase.

Paket ini adalah overlay: `lib/`, `assets/`, `pubspec.yaml`, dan dokumen, ditimpa ke project Flutter baru.

## Pasang

1. Buat project: `flutter create --org com.kelompok4 --project-name bimbingan_online mobile`
2. Ekstrak zip ini ke folder `mobile`, timpa semua file.
3. `flutter pub get`
4. Hubungkan Firebase (project yang sama dengan backend): `dart pub global activate flutterfire_cli`, lalu `flutterfire configure` dan pilih Android (dan iOS bila perlu). Perintah ini membuat `google-services.json` dan memasang plugin Gradle.
5. Android, `android/app/build.gradle` (atau `.kts`): ubah `minSdk` menjadi 23.
6. Android, `android/app/src/main/AndroidManifest.xml`: tambahkan di dalam `<manifest>`
   `<uses-permission android:name="android.permission.INTERNET"/>` dan
   `<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>`, serta atribut
   `android:usesCleartextTraffic="true"` pada tag `<application>` (untuk backend HTTP saat pengembangan).
7. Google Sign In: daftarkan SHA-1 debug (`cd android` lalu `./gradlew signingReport`) di Firebase Project settings, lalu jalankan `flutterfire configure` lagi agar `google-services.json` diperbarui.
8. Google Calendar (F14): aktifkan Google Calendar API di Google Cloud Console (project yang sama), atur OAuth consent screen mode Testing, dan tambahkan email tutor sebagai test user.
9. Ganti teks `AppConfig.paymentInstruction` di `lib/core/config/app_config.dart` dengan nomor rekening yang sebenarnya.

## Menjalankan

Backend harus aktif (`php artisan serve --host=0.0.0.0 --port=8000`).

* Emulator Android: `flutter run`
* HP asli: `flutter run --dart-define=API_BASE_URL=http://IP_LAPTOP:8000/api`

Pemeriksaan: `flutter analyze --no-fatal-infos`, `flutter test`, build: `flutter build apk`.

## Akun uji

Buat akun di Firebase Authentication sesuai seeder backend: `admin@bimbel.test`, `tutor1@bimbel.test`, `tutor2@bimbel.test`, `siswa1@bimbel.test`, `siswa2@bimbel.test`. Saat login pertama role terbaca otomatis dari backend. Orang baru yang mendaftar sendiri otomatis menjadi siswa.

## Alur uji

1. Admin: tambah kelas, lihat pengguna.
2. Siswa: buka Katalog, daftar kelas, unggah bukti transfer.
3. Admin: Pembayaran, buka detail, setujui.
4. Tutor: buka kelas, tambah materi dan tugas, buat sesi (Google Meet).
5. Siswa: unduh materi (cek menu Materi offline), kumpulkan tugas, lihat jadwal, kirim pesan di tab Forum.
6. Tutor: Penilaian, beri nilai, buka Rekap nilai dan ekspor PDF.
7. Siswa: tab Nilai dan Notifikasi.

## Dokumen

`docs/screen_inventory.md`, `docs/api_mapping.md`, `docs/design_system.md`, `docs/integration_notes.md`. Kontrak API lengkap ada di `API_CONTRACT.md` pada paket backend.

## Status pengujian

Belum dikompilasi karena lingkungan penyusun tidak punya Flutter SDK. Sudah diperiksa otomatis: sintaks Dart seluruh file (parser tree-sitter), semua impor dan nama kelas saling konsisten, paket yang diimpor ada di `pubspec.yaml`, 85 ikon Material yang dipakai ada di Flutter terbaru, dan parameter widget utama sesuai sumber Flutter. Bila `flutter analyze` atau build menampilkan galat, salin pesannya lengkap untuk diperbaiki.
