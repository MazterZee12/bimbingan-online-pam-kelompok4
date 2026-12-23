# Tutoria — Aplikasi Manajemen Bimbingan Online

Aplikasi manajemen bimbingan belajar online untuk tiga peran (admin, tutor, siswa). Tugas Besar Pengembangan Aplikasi Mobile (PAM), Institut Teknologi Del, Kelompok 4, Studi Kasus IV.

![Laravel](https://img.shields.io/badge/Laravel-13-FF2D20?logo=laravel&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-Provider-02569B?logo=flutter&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-REST%20API-4169E1?logo=postgresql&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20FCM%20%7C%20Firestore-FFCA28?logo=firebase&logoColor=black)

## Fitur

| Kode | Fitur | Peran |
|---|---|---|
| F01 | Registrasi dan login (Firebase Auth email atau Google), role dipetakan di backend | Semua |
| F02 | Kelola pengguna, aktif dan nonaktif | Admin |
| F03 | Kelola kelas bimbingan | Admin |
| F04 | Pendaftaran kelas dan unggah bukti transfer | Siswa |
| F05 | Verifikasi pembayaran, setujui atau tolak dengan catatan | Admin |
| F06 | Kelola materi (PDF, gambar, tautan video) | Tutor |
| F07 | Akses dan unduh materi, tersimpan offline di SQLite | Siswa |
| F08 | Kelola tugas dengan tenggat dan bobot | Tutor |
| F09 | Pengumpulan tugas, ditandai terlambat bila lewat tenggat | Siswa |
| F10 | Penilaian dan umpan balik, daftar siswa yang belum mengumpulkan | Tutor |
| F11, F12 | Pengumuman umum dan per kelas | Admin, Tutor, Siswa |
| F13 | Rekap nilai berbobot dengan ekspor PDF | Tutor, Siswa |
| F14 | Jadwal sesi bimbingan dengan Google Calendar dan Google Meet | Tutor, Siswa |
| F15 | Notifikasi push FCM dan inbox notifikasi | Semua |
| F16 | Forum diskusi kelas real-time (Cloud Firestore) | Tutor, Siswa |

## Arsitektur

```mermaid
flowchart LR
  A["Aplikasi Flutter"] -->|"REST dan Firebase ID Token"| B["Laravel REST API"]
  B --> C[("PostgreSQL")]
  A --> D["Firebase Auth"]
  A --> E["Cloud Firestore"]
  B -->|"FCM dan sinkron anggota forum"| F["Firebase"]
  A --> G["Google Calendar API"]
```

Backend memverifikasi Firebase ID Token langsung dengan kunci publik Google (tanpa service account), memetakan akun ke role di database, lalu setiap request diotorisasi per role dan per kelas.

## Struktur repositori

| Folder | Isi |
|---|---|
| `backend/` | Laravel 13 REST API, migration, seeder, tes, koleksi Postman, `docs/API_CONTRACT.md` |
| `mobile/` | Aplikasi Flutter (Provider, SQLite, Firebase), `docs/` berisi inventaris layar dan design system |

## Menjalankan

Backend: lihat `backend/README.md`. Ringkasnya `composer install`, salin `.env.additions` ke `.env`, `php artisan migrate --seed`, lalu `php artisan serve --host=0.0.0.0`.

Mobile: lihat `mobile/README.md`. Ringkasnya `flutter pub get`, `flutterfire configure`, lalu `flutter run --dart-define=API_BASE_URL=http://IP_LAPTOP:8000/api`.

## Teknologi

| Lapisan | Teknologi |
|---|---|
| Mobile | Flutter, Provider, sqflite, Firebase Auth, FCM, Cloud Firestore, Google Sign In, Google Calendar API |
| Backend | Laravel 13, PostgreSQL, firebase/php-jwt, dompdf |
| Keamanan | Verifikasi token RS256 per request, middleware role, file privat dengan unduhan bertoken, aturan Firestore berbasis keanggotaan kelas |

## Dokumentasi

* Kontrak API: `backend/docs/API_CONTRACT.md`
* Koleksi uji: `backend/postman/`
* Layar dan design system: `mobile/docs/`
