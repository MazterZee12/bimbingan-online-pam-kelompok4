# Backend Bimbingan Online (Laravel REST API)

Tugas Besar PAM, Kelompok 4, Studi Kasus IV: Aplikasi Manajemen Bimbingan Online.

Paket ini adalah **overlay**: kumpulan file yang ditimpa ke project Laravel baru, bukan project Laravel utuh. Isinya fungsi F01 sampai F14 (wajib) dan F15 (notifikasi) dengan 63 endpoint. F16 (forum) memakai Cloud Firestore dari Flutter, backend hanya menjaga keanggotaannya.

## Isi paket

* `app/`: model, controller (`Http/Controllers/Api`), middleware, service, command
* `database/`: 13 migration dan seeder
* `routes/api.php`: seluruh endpoint, `bootstrap/app.php`: pendaftaran middleware
* `config/firebase.php`, `config/bimbingan.php`
* `resources/views/pdf/recap.blade.php`: template PDF rekap nilai
* `firestore.rules`: aturan keamanan forum
* `postman/`: koleksi uji (75 request), `docs/API_CONTRACT.md`: kontrak API untuk Flutter
* `tests/Unit/`: tes verifikasi token dan hitung nilai
* `lang/id/validation.php`: pesan validasi berbahasa Indonesia (aktif lewat `APP_LOCALE=id`)
* `.env.additions`: nilai yang disalin ke `.env`

## Pasang (sekali saja)

Prasyarat: PHP 8.3 atau lebih baru (syarat Laravel 13), Composer, MySQL, Git.

1. Buat project baru: `composer create-project laravel/laravel backend`
2. Ekstrak isi zip ini ke folder `backend`, pilih timpa semua file. File bawaan yang ditimpa: `bootstrap/app.php`, `routes/console.php`, `app/Http/Controllers/Controller.php`, `app/Models/User.php`, `database/seeders/DatabaseSeeder.php`, dan `database/migrations/0001_01_01_000000_create_users_table.php`.
3. Pasang paket: `composer require firebase/php-jwt barryvdh/laravel-dompdf`
4. Buka `.env`, hapus baris `DB_*` bawaan lalu salin isi `.env.additions` (database MySQL dan pengaturan Firebase). Isi `FIREBASE_PROJECT_ID`.
5. Buat database kosong bernama `bimbingan_online` (phpMyAdmin atau `CREATE DATABASE bimbingan_online CHARACTER SET utf8mb4;`).
6. Jalankan: `php artisan migrate --seed`
7. Jalankan server: `php artisan serve --host=0.0.0.0 --port=8000`, lalu buka `http://127.0.0.1:8000/up`.

Jangan menjalankan `php artisan install:api`, perintah itu tidak dibutuhkan dan menimpa `bootstrap/app.php`.

## Setup Firebase

1. Firebase Console, pilih project, menu Authentication, tab Sign-in method: aktifkan Email/Password dan Google.
2. Project settings, tab General: salin Project ID ke `FIREBASE_PROJECT_ID` dan salin Web API Key untuk Postman.
3. Authentication, tab Users, Add user: buat akun dengan email yang sama seperti seeder dan satu password yang sama (misalnya `Password123`): `admin@bimbel.test`, `tutor1@bimbel.test`, `tutor2@bimbel.test`, `siswa1@bimbel.test`, `siswa2@bimbel.test`. Jika ingin admin memakai Gmail sendiri, isi `SEED_ADMIN_EMAIL` di `.env` sebelum `migrate --seed` dan masuk dengan Google.
4. Opsional untuk F15 (push) dan F16 (forum): Project settings, tab Service accounts, Generate new private key. Simpan file sebagai `storage/app/firebase-service-account.json` (folder ini diabaikan Git secara bawaan), isi `FIREBASE_CREDENTIALS=storage/app/firebase-service-account.json`, lalu jalankan `php artisan firestore:sync-members` sekali.
5. Opsional untuk F16: buat Firestore Database, buka tab Rules, tempel isi `firestore.rules`, lalu Publish.

Verifikasi token tidak membutuhkan service account, cukup Project ID. Service account hanya untuk push FCM dan sinkronisasi forum.

## Cara kerja login (F01)

1. Flutter masuk ke Firebase (email dan password atau Google Sign In) lalu mengambil ID token.
2. Flutter mengirim `POST /api/auth/login` dengan `{ "id_token": "..." }`.
3. Backend memverifikasi tanda tangan token memakai kunci publik Google, mencocokkan `aud`, `iss`, dan masa berlaku, lalu mencari user berdasarkan Firebase UID.
4. Jika belum ada, backend mencari akun yang didaftarkan admin dengan email yang sama dan menautkannya. Jika tidak ada juga, dibuat akun baru dengan role siswa.
5. Setiap request berikutnya cukup memakai header Bearer yang sama, tidak ada token sesi tersendiri.

## Uji dengan Postman

1. Import `postman/Bimbingan_Online.postman_collection.json`.
2. Isi variabel koleksi `firebaseApiKey` (Web API Key) dan `password`. Variabel `baseUrl` bawaannya `http://127.0.0.1:8000/api`.
3. Jalankan folder `00 Token Firebase` lebih dulu (token berlaku satu jam), lalu folder `01` sampai `15` berurutan. Pada request unggah file, pilih file di tab Body.
4. Alur lengkap yang diuji: login, admin menambah kelas, siswa mendaftar dan mengunggah bukti, admin menyetujui, tutor mengunggah materi dan tugas, siswa mengumpulkan, tutor menilai, rekap nilai, lalu folder `99 Pembersihan`.

Kelas contoh bernomor 1 milik `tutor1`, sehingga variabel `classId=1` dan `tutorId=2` sudah sesuai.

Tes otomatis: `php artisan test` (isinya tes verifikasi token Firebase dan perhitungan nilai).

## Aturan dan asumsi (bahan laporan)

1. Pembayaran lewat unggah bukti transfer, tanpa payment gateway. Status pendaftaran: `menunggu_pembayaran`, `menunggu_verifikasi`, lalu `aktif` atau `ditolak`. Pembayaran yang ditolak boleh diunggah ulang. Kelas gratis langsung aktif.
2. Kuota dihitung dari semua pendaftaran selain yang ditolak, dengan penguncian baris agar tidak terlampaui.
3. Pengumpulan tugas setelah tenggat ditandai terlambat. Jawaban hanya dapat diubah sebelum tenggat dan sebelum dinilai.
4. Nilai akhir berbobot dihitung dari tugas yang sudah dinilai: jumlah (nilai x bobot) dibagi jumlah bobot tugas yang dinilai.
5. Pengguna yang mendaftar sendiri otomatis menjadi siswa. Admin dan tutor didaftarkan admin lewat email, lalu orangnya mendaftar atau masuk dengan email yang sama.
6. Admin dapat mengelola isi semua kelas, tutor hanya kelas yang diampu, siswa hanya kelas yang sudah aktif.
7. Semua file (bukti bayar, materi, tugas, jawaban) disimpan privat di `storage/app/private` dan hanya bisa diunduh lewat endpoint yang memeriksa token dan hak akses.
8. Waktu disimpan dan dikirim dalam UTC, konversi ke waktu lokal dilakukan di Flutter.
9. F15: inbox notifikasi selalu aktif. Push FCM aktif bila service account diisi. Pengingat tenggat berjalan lewat `php artisan schedule:work` selama pengembangan.
10. F14: event Google Calendar dan tautan Meet dibuat di Flutter, backend menyimpan jadwal, `meet_link`, dan `google_event_id`.

## Catatan keamanan

* `FIREBASE_REQUIRE_VERIFIED_EMAIL=false` dipilih agar demo mudah. Dengan nilai ini, orang yang mendaftar ke Firebase memakai email yang sudah didaftarkan admin bisa mengambil role akun tersebut sebelum pemilik aslinya. Untuk penggunaan sungguhan ubah menjadi `true` dan buat Flutter mengirim email verifikasi.
* Jangan membagikan atau meng-commit file service account.

## Masalah yang sering muncul

| Gejala | Penyebab dan solusi |
|---|---|
| `Table 'users' already exists` | Migration users bawaan tidak tertimpa. Hapus file `*_create_users_table.php` bawaan Laravel yang namanya berbeda dari milik paket ini |
| 500 `FIREBASE_PROJECT_ID belum diisi` | Isi `.env`, lalu `php artisan config:clear` |
| 401 token tidak valid | Project ID salah, token lebih dari satu jam, atau jam laptop tidak akurat |
| 401 `not_registered` | Panggil `POST /api/auth/login` lebih dulu |
| 403 verifikasi email | `FIREBASE_REQUIRE_VERIFIED_EMAIL` bernilai true tetapi email belum diverifikasi |
| Unggah file gagal untuk file besar | Naikkan `upload_max_filesize=12M` dan `post_max_size=14M` di `php.ini`, lalu restart |
| `Class Barryvdh\DomPDF\Facade\Pdf not found` | Jalankan `composer require barryvdh/laravel-dompdf` |
| Emulator Android tidak bisa terhubung | Pakai `http://10.0.2.2:8000/api`. Untuk HTTP biasa tambahkan `android:usesCleartextTraffic="true"` di `AndroidManifest.xml` |

## Status pengujian

Sudah diuji di lingkungan penyusun: sintaks seluruh file PHP, kecocokan 63 route dengan controller, urutan migration dan foreign key, kelengkapan import, serta 17 tes logika (verifikasi Firebase ID token dengan library php-jwt asli termasuk serangan alg none dan HS256, dan perhitungan nilai).

Belum diuji karena lingkungan penyusun tidak dapat mengunduh paket Laravel: eksekusi pada Laravel dan MySQL sungguhan (query Eloquent, migrasi), pembuatan PDF, push FCM, sinkronisasi Firestore, dan `firestore.rules`. Bila ada error saat dijalankan, salin pesan errornya lengkap beserta baris yang disebut.
