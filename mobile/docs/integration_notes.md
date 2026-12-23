# Catatan integrasi

## Alur autentikasi

1. Firebase Auth (email dan kata sandi, atau Google) menghasilkan ID token.
2. `POST /api/auth/login` menukar token menjadi data pengguna dan role. Hasilnya disimpan di `SessionStore` agar aplikasi tetap terbuka saat offline.
3. Setiap request berikutnya membawa `Authorization: Bearer <ID token>` yang diambil segar oleh `ApiClient` (SDK Firebase menyegarkan token otomatis).
4. Bila backend membalas 401, `ApiClient.onUnauthorized` mengeluarkan pengguna ke layar login.
5. Role menentukan shell di `AppGate`. Otorisasi sebenarnya tetap dilakukan backend.

## Keputusan desain

| Topik | Keputusan |
|---|---|
| State management | Provider. Provider global: `AuthProvider`, `NotificationProvider`, `OfflineProvider`. Data per layar memakai `AsyncProvider<T>` yang dibuat di layar masing masing |
| Impor | Semua impor memakai `package:bimbingan_online/...` |
| Paket tambahan | Tidak memakai paket kalender, grafik, atau intl. Format tanggal dan grafik dibuat sendiri |
| Versi paket | Firebase 3.x dan 5.x, `google_sign_in` 6.x (API `GoogleSignIn().signIn()` yang dipakai kode), `googleapis` 13.x |
| Waktu | Dikirim ke backend dalam UTC (`Fmt.apiTime`), ditampilkan dalam waktu perangkat |

## F07 Materi offline

`OfflineDb` (SQLite) mencatat `downloaded_materials(material_id, user_id, class_id, class_name, title, file_name, local_path, downloaded_at)`. File disimpan di folder dokumen aplikasi per pengguna lewat `DownloadService`. Daftar offline dibaca dari SQLite sehingga dapat dibuka tanpa internet.

## F14 Google Calendar dan Meet

`CalendarService` membuat event dengan `conferenceData` memakai akun Google tutor (scope `calendar.events`), mengundang siswa kelas sebagai peserta, lalu `meet_link` dan `google_event_id` disimpan ke backend. Siswa memakai tautan "Tambahkan ke Google Calendar" yang tidak butuh izin OAuth.

Prasyarat: Google Calendar API aktif di Google Cloud, OAuth consent screen mode Testing dengan email tutor sebagai test user, dan SHA-1 terdaftar di Firebase.

## F15 Notifikasi

Inbox selalu bekerja (data dari backend). Push FCM aktif setelah izin diberikan dan backend memakai service account. Ketuk notifikasi membuka halaman terkait lewat `NotificationRouter`.

## F16 Forum

Pesan di `classes/{classId}/messages` dengan lima field tetap. Aturan akses ada di `firestore.rules` pada paket backend dan bergantung pada dokumen anggota yang disinkronkan backend. Jika forum menampilkan pesan tidak punya akses, jalankan `php artisan firestore:sync-members` dan pastikan aturan sudah dipublikasikan.

## Keterbatasan yang diketahui

1. Kode ditulis tanpa Flutter SDK, sehingga belum pernah dikompilasi. Sintaks, impor, nama kelas, ikon, dan parameter widget utama sudah diperiksa otomatis, tetapi `flutter analyze` dan build pertama masih perlu dijalankan.
2. Nomor rekening pembayaran belum ada di backend, ubah `AppConfig.paymentInstruction`.
3. Dark Mode dan screenshot Edumy belum dikerjakan.
4. Tombol Gabung Meet bergantung pada event Google yang berhasil dibuat tutor.
5. Daftar tugas tab Tugas siswa dan tutor dimuat per kelas (satu request per kelas).
