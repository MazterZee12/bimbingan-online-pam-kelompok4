# Kontrak API Tutoria — Bimbingan Online

Dokumen ini ditulis dari kode backend (`routes/api.php` dan controller) dan menjadi acuan integrasi Flutter. Frontend tidak perlu dan tidak boleh mengarang endpoint, semua yang tersedia ada di tabel di bawah.

## Konvensi

1. Base URL: `http://10.0.2.2:8000/api` untuk emulator Android, `http://IP_LAPTOP:8000/api` untuk HP asli, `http://127.0.0.1:8000/api` untuk iOS simulator.
2. Semua request memakai header `Accept: application/json`. Body JSON memakai `Content-Type: application/json`. Unggah file memakai `multipart/form-data`.
3. Autentikasi: header `Authorization: Bearer <Firebase ID Token>` pada setiap request, kecuali `POST /api/auth/login`. ID token berlaku satu jam, ambil dengan `getIdToken()` sebelum request (SDK Firebase menyegarkannya otomatis).
4. Respons sukses berbentuk `{ "data": ..., "message": "opsional" }`. Pengecualian: `GET /api/notifications` menambah `unread_count`, dan file (unduhan, bukti transfer, PDF) dikirim sebagai isi file, bukan JSON.
5. Respons gagal:
   * 401: `{ "message": "..." }`. Bila akun Firebase belum punya data di backend ada tambahan `"code": "not_registered"`, panggil login lebih dulu.
   * 403: `{ "message": "..." }` untuk akun nonaktif atau tidak punya akses.
   * 404: `{ "message": "..." }`.
   * 409: konflik, misalnya sudah terdaftar, kelas sudah punya pendaftar, pembayaran sudah diproses.
   * 422: `{ "message": "...", "errors": { "field": ["pesan"] } }` untuk validasi, berbahasa Indonesia bila `APP_LOCALE=id`. Aturan bisnis seperti kuota penuh atau tenggat lewat memakai 422 dengan `message` saja.
6. Waktu dikirim sebagai ISO 8601 UTC, contoh `2027-01-15T16:59:00.000000Z`. Ubah ke waktu lokal dengan `DateTime.parse(teks).toLocal()`. Saat mengirim waktu, gunakan ISO 8601 dengan offset (`2027-01-12T16:00:00+07:00`) atau `2027-01-12 16:00:00`.
7. Nama relasi dikirim dalam snake_case: `class_room`, `latest_payment`, `my_submission`.
8. File dilindungi. Kolom `file_url`, `attachment_url`, dan `proof_url` adalah endpoint yang wajib memakai header Bearer, misalnya `Image.network(url, headers: {...})`.
9. Tidak ada paginasi. Daftar dikirim utuh, kecuali notifikasi yang memakai `limit`.
10. Mengubah data yang memiliki file: kirim `POST` multipart ke path `PUT` yang sama (materi dan tugas). `PUT` hanya untuk body JSON.

## Alur autentikasi (F01)

1. Flutter masuk lewat Firebase Auth (email dan password, atau Google Sign In).
2. Ambil `idToken = await user.getIdToken()`.
3. `POST /api/auth/login` dengan body `{ "id_token": "..." }`. Respons `data` berisi data user dan `role.name`.
4. Simpan user dan role secara lokal, arahkan ke dashboard sesuai `role.name`: `admin`, `tutor`, atau `siswa`.
5. Semua request berikutnya memakai Bearer token. Bila menerima 401 dengan `code: not_registered`, ulangi langkah 3.
6. Pengguna yang mendaftar sendiri otomatis menjadi `siswa`. Admin dan tutor dibuat admin lewat `POST /api/admin/users` (pra daftar berdasarkan email). Orang tersebut lalu mendaftar atau masuk di aplikasi dengan email yang sama dan rolenya terbaca otomatis. Karena itu Flutter perlu layar Daftar (`createUserWithEmailAndPassword`) selain layar Login.
7. Backend adalah sumber otorisasi. Pengecekan role di Flutter hanya untuk pengaturan tampilan.

## Nilai enumerasi

| Nama | Nilai |
|---|---|
| Role | `admin`, `tutor`, `siswa` |
| Status pendaftaran (`enrollments.status`) | `menunggu_pembayaran`, `menunggu_verifikasi`, `aktif`, `ditolak` |
| Status pembayaran (`payments.status`) | `menunggu_verifikasi`, `disetujui`, `ditolak` |

## Daftar endpoint


### F01 Registrasi dan Login

| Method | Path | Akses | Fungsi | Parameter |
|---|---|---|---|---|
| POST | `/api/auth/login` | tanpa token | Tukar Firebase ID Token menjadi data user dan role | body: id_token (wajib), atau header Bearer |
| GET | `/api/me` | semua role | Data pengguna yang sedang login |  |
| PUT | `/api/me` | semua role | Ubah profil sendiri | name, phone |

### F02 Kelola Pengguna

| Method | Path | Akses | Fungsi | Parameter |
|---|---|---|---|---|
| GET | `/api/admin/users` | admin | Daftar pengguna | query: role, active, q |
| POST | `/api/admin/users` | admin | Tambah pengguna (pra daftar lewat email) | name, email, role (admin, tutor, atau siswa), phone |
| GET | `/api/admin/users/{id}` | admin | Detail pengguna |  |
| PUT | `/api/admin/users/{id}` | admin | Ubah pengguna | name, phone, role |
| PATCH | `/api/admin/users/{id}/active` | admin | Aktifkan atau nonaktifkan akun | is_active (boolean) |

### F03 Kelola Kelas Bimbingan

| Method | Path | Akses | Fungsi | Parameter |
|---|---|---|---|---|
| POST | `/api/admin/classes` | admin | Tambah kelas | name, subject, level, description, tutor_id, schedule, quota, fee, is_active |
| PUT | `/api/admin/classes/{id}` | admin | Ubah kelas | field yang sama, semuanya opsional |
| GET | `/api/classes/{id}` | admin | Detail kelas |  |
| DELETE | `/api/admin/classes/{id}` | admin | Hapus kelas (ditolak 409 bila sudah ada pendaftar) |  |
| GET | `/api/classes` | semua role | Daftar kelas. Admin semua, tutor kelas sendiri, siswa katalog kelas aktif | query: q, level, subject, mine=1 (siswa) |
| GET | `/api/classes/{id}/students` | admin, tutor | Peserta aktif kelas |  |

### F04 Pendaftaran dan Pembayaran Kelas

| Method | Path | Akses | Fungsi | Parameter |
|---|---|---|---|---|
| GET | `/api/classes` | siswa | Katalog kelas | query: q, level, subject |
| GET | `/api/classes/{id}` | siswa | Detail kelas |  |
| POST | `/api/classes/{id}/enroll` | siswa | Daftar kelas (status menunggu_pembayaran, atau aktif bila gratis) |  |
| POST | `/api/enrollments/{id}/payment` | siswa | Unggah bukti transfer (multipart) | bank_name, sender_name, amount (opsional), proof (jpg, png, pdf, maksimal 5 MB) |
| GET | `/api/enrollments` | siswa | Daftar pendaftaran milik siswa beserta pembayaran terakhir |  |
| GET | `/api/enrollments/{id}` | semua role | Detail pendaftaran beserta riwayat pembayarannya |  |
| GET | `/api/payments` | siswa | Riwayat pembayaran siswa |  |

### F05 Verifikasi Pembayaran

| Method | Path | Akses | Fungsi | Parameter |
|---|---|---|---|---|
| GET | `/api/admin/payments` | admin | Daftar pembayaran | query: status |
| GET | `/api/admin/payments/{id}` | admin | Detail pembayaran |  |
| GET | `/api/payments/{id}/proof` | admin | Lihat bukti transfer (gambar atau PDF). Admin atau pemilik pembayaran |  |
| POST | `/api/admin/payments/{id}/approve` | admin | Setujui pembayaran, pendaftaran menjadi aktif | note (opsional) |
| POST | `/api/admin/payments/{id}/reject` | admin | Tolak pembayaran (alternatif dari approve) | note (wajib) |

### F06 Kelola Materi

| Method | Path | Akses | Fungsi | Parameter |
|---|---|---|---|---|
| POST | `/api/classes/{id}/materials` | admin, tutor | Tambah materi (multipart) | title, description, meeting_no, video_url, file (pdf, gambar, doc, ppt, maksimal 10 MB). Isi file atau video_url |
| GET | `/api/classes/{id}/materials` | admin, tutor | Daftar materi kelas |  |
| GET | `/api/materials/{id}` | admin, tutor | Detail materi |  |
| POST | `/api/materials/{id}` | admin, tutor | Ubah materi. POST multipart (ganti file) atau PUT JSON | field yang sama, semuanya opsional |
| DELETE | `/api/materials/{id}` | admin, tutor | Hapus materi |  |

### F07 Akses dan Unduh Materi Offline

| Method | Path | Akses | Fungsi | Parameter |
|---|---|---|---|---|
| GET | `/api/classes/{id}/materials` | siswa | Daftar materi (siswa aktif) |  |
| GET | `/api/materials/{id}/download` | siswa | Unduh file materi. Simpan ke penyimpanan perangkat dan catat di SQLite |  |

### F08 Kelola Tugas

| Method | Path | Akses | Fungsi | Parameter |
|---|---|---|---|---|
| POST | `/api/classes/{id}/assignments` | admin, tutor | Buat tugas (multipart) | title, instruction, deadline, weight (0 sampai 100), attachment |
| GET | `/api/classes/{id}/assignments` | admin, tutor | Daftar tugas (ada submissions_count dan graded_count) |  |
| GET | `/api/assignments/{id}` | admin, tutor | Detail tugas |  |
| POST | `/api/assignments/{id}` | admin, tutor | Ubah tugas. POST multipart atau PUT JSON | field yang sama, semuanya opsional |
| GET | `/api/assignments/{id}/attachment` | admin, tutor | Unduh lampiran tugas |  |
| DELETE | `/api/assignments/{id}` | admin, tutor | Hapus tugas |  |

### F09 Pengumpulan Tugas

| Method | Path | Akses | Fungsi | Parameter |
|---|---|---|---|---|
| GET | `/api/classes/{id}/assignments` | siswa | Daftar tugas beserta my_submission dan nilainya |  |
| POST | `/api/assignments/{id}/submissions` | siswa | Kumpulkan atau ubah jawaban (multipart). Ubah hanya sebelum tenggat dan sebelum dinilai | file (pdf, doc, docx, jpg, png, zip, maksimal 10 MB), note |
| GET | `/api/assignments/{id}/submissions/me` | siswa | Pengumpulan milik sendiri (data null bila belum ada) |  |
| GET | `/api/submissions/{id}/file` | siswa | Unduh file jawaban sendiri |  |

### F10 Penilaian Tugas

| Method | Path | Akses | Fungsi | Parameter |
|---|---|---|---|---|
| GET | `/api/assignments/{id}/submissions` | admin, tutor | Daftar pengumpulan dan siswa yang belum mengumpulkan (submissions, not_submitted) |  |
| PUT | `/api/submissions/{id}/grade` | admin, tutor | Beri atau ubah nilai | score (0 sampai 100), feedback |

### F11 Kelola Pengumuman

| Method | Path | Akses | Fungsi | Parameter |
|---|---|---|---|---|
| POST | `/api/announcements` | admin | Pengumuman umum (class_id kosong, hanya admin) | title, body, class_id (opsional) |
| POST | `/api/announcements` | admin, tutor | Pengumuman kelas (admin atau tutor pengampu) | title, body, class_id |
| PUT | `/api/announcements/{id}` | admin | Ubah pengumuman | title, body |
| DELETE | `/api/announcements/{id}` | admin | Hapus pengumuman |  |

### F12 Lihat Pengumuman

| Method | Path | Akses | Fungsi | Parameter |
|---|---|---|---|---|
| GET | `/api/announcements` | siswa | Daftar pengumuman untuk siswa (umum dan kelas yang diikuti) | query: class_id, scope=general |
| GET | `/api/announcements/{id}` | semua role | Detail pengumuman |  |

### F13 Rekap Nilai Siswa

| Method | Path | Akses | Fungsi | Parameter |
|---|---|---|---|---|
| GET | `/api/recap` | siswa | Ringkasan nilai akhir di semua kelas yang diikuti |  |
| GET | `/api/classes/{id}/recap` | siswa | Rekap nilai satu kelas (siswa hanya dirinya sendiri) |  |
| GET | `/api/classes/{id}/recap` | admin, tutor | Rekap nilai semua siswa kelas |  |
| GET | `/api/classes/{id}/recap/pdf` | admin, tutor | Ekspor rekap ke PDF (berlaku juga untuk siswa) |  |

### F14 Jadwal Sesi Bimbingan

| Method | Path | Akses | Fungsi | Parameter |
|---|---|---|---|---|
| POST | `/api/classes/{id}/sessions` | admin, tutor | Simpan sesi. Event Calendar dan tautan Meet dibuat di Flutter | title, description, starts_at, ends_at, meet_link, google_event_id |
| GET | `/api/sessions` | siswa | Semua sesi sesuai role | query: upcoming=1 |
| GET | `/api/classes/{id}/sessions` | siswa | Sesi satu kelas |  |
| PUT | `/api/sessions/{id}` | admin, tutor | Ubah sesi | field yang sama, semuanya opsional |
| DELETE | `/api/sessions/{id}` | admin, tutor | Hapus sesi |  |

### F15 Notifikasi

| Method | Path | Akses | Fungsi | Parameter |
|---|---|---|---|---|
| POST | `/api/device-tokens` | siswa | Simpan token FCM perangkat | token, platform |
| GET | `/api/notifications` | siswa | Inbox notifikasi (ada unread_count) | query: unread=1, limit |
| GET | `/api/notifications/unread-count` | siswa | Jumlah belum dibaca |  |
| POST | `/api/notifications/{id}/read` | siswa | Tandai satu notifikasi dibaca |  |
| POST | `/api/notifications/read-all` | siswa | Tandai semua dibaca |  |
| DELETE | `/api/device-tokens` | siswa | Hapus token saat logout | token |

### Bonus Fungsi tambahan

| Method | Path | Akses | Fungsi | Parameter |
|---|---|---|---|---|
| GET | `/api/dashboard` | semua role | Ringkasan dashboard sesuai role |  |

### F16 Forum Diskusi Kelas (Opsional)

Tidak ada endpoint Laravel. Forum memakai Cloud Firestore langsung dari Flutter pada koleksi `classes/{classId}/messages`. Backend menjaga dokumen anggota `classes/{classId}/members/{firebaseUid}` agar aturan keamanan di `firestore.rules` hanya mengizinkan tutor dan siswa aktif kelas tersebut.


## Bentuk data

Kolom bertanda `?` hanya ada pada endpoint tertentu. Angka uang dan nilai berupa number.

```
User          { id, role_id, name, email, phone, photo_url, is_active, created_at, updated_at,
                role: { id, name, label } }
Kelas         { id, name, subject, level, description, tutor_id, schedule, quota, fee, is_active,
                tutor: { id, name, email },
                seats_taken?, seats_left?, my_enrollment_id?, my_enrollment_status? }   // pada daftar dan detail
Pendaftaran   { id, user_id, class_id, status, created_at, updated_at,
                class_room?, latest_payment?, payments? }
Pembayaran    { id, enrollment_id, amount, bank_name, sender_name, status, note, verified_by, verified_at,
                proof_url, created_at, updated_at, enrollment?: { user, class_room }, verifier? }
Materi        { id, class_id, title, description, meeting_no, file_name, video_url, file_url, created_at, updated_at }
Tugas         { id, class_id, title, instruction, attachment_name, attachment_url, deadline, weight,
                submissions_count?, graded_count?,      // untuk admin dan tutor
                my_submission? }                        // untuk siswa, null bila belum mengumpulkan
Pengumpulan   { id, assignment_id, user_id, file_name, file_url, note, is_late, submitted_at,
                grade: Nilai | null, user?: { id, name, email } }
Nilai         { id, submission_id, score, feedback, graded_by, graded_at }
Pengumuman    { id, class_id | null, author_id, title, body, created_at, updated_at,
                author: { id, name }, class_room: { id, name } | null }
Sesi          { id, class_id, title, description, starts_at, ends_at, meet_link, google_event_id, created_by,
                class_room?: { id, name } }
Notifikasi    { id, user_id, type, title, body, data: { type, ...id terkait } | null, read_at | null, created_at }
```

Daftar pengumpulan tugas (`GET /api/assignments/{id}/submissions`) berbentuk `{ data: { submissions: [Pengumpulan], not_submitted: [{ id, name, email }] } }`.

Rekap nilai (`GET /api/classes/{id}/recap`):

```
data: {
  class: { id, name, subject },
  assignments: [ { id, title, weight, deadline } ],
  students: [ {
    student: { id, name, email },
    items: [ { assignment_id, title, weight, submitted, is_late, score | null, feedback | null } ],
    summary: { average | null, final | null, graded, total }
  } ]
}
```

`items` berurutan menurut tenggat sehingga langsung dapat dipakai untuk grafik perkembangan. Nilai akhir berbobot dihitung hanya dari tugas yang sudah dinilai: jumlah (nilai x bobot) dibagi jumlah bobot tugas yang dinilai. Siswa hanya menerima dirinya sendiri pada `students`.

Dashboard (`GET /api/dashboard`), isi menyesuaikan role:

```
admin: { role, users: { admin, tutor, siswa }, classes, active_enrollments, pending_payments,
         stats_7d: { new_users, new_enrollments, submissions }, recent_payments: [Pembayaran], recent_users: [User] }
tutor: { role, classes, students, to_grade, upcoming_sessions: [Sesi], recent_submissions: [Pengumpulan] }
siswa: { role, classes, due_soon: [Tugas], grade_summary: { average_score | null, graded_count },
         upcoming_sessions: [Sesi], latest_announcements: [Pengumuman], recent_activity: [Pengumpulan] }
```

## Catatan integrasi

### F07 Materi offline (SQLite di Flutter)

Unduh `file_url` dengan header Bearer, simpan file dengan `path_provider`, lalu catat metadata di SQLite, misalnya tabel `downloaded_materials(material_id, class_id, title, file_name, local_path, downloaded_at)`. Daftar materi offline dibaca dari tabel ini sehingga bisa dibuka tanpa internet.

### F14 Google Calendar dan Meet

Backend hanya menyimpan jadwal. Flutter membuat event memakai akun Google tutor dengan scope `https://www.googleapis.com/auth/calendar.events` dan `conferenceData.createRequest`, lalu mengirim `hangoutLink` sebagai `meet_link` dan `id` event sebagai `google_event_id` ke `POST /api/classes/{id}/sessions`. Siswa membaca jadwal dari backend, tombol Gabung Meet membuka `meet_link`.

### F15 Notifikasi

Setelah login, minta izin notifikasi, ambil token FCM, lalu `POST /api/device-tokens`. Saat logout panggil `DELETE /api/device-tokens`. Setiap notifikasi (push maupun inbox) membawa `data.type` dan id terkait untuk membuka halaman yang tepat. Pada push FCM semua nilai `data` berupa string.

| type | Isi data | Halaman tujuan |
|---|---|---|
| `payment` | payment_id | admin: detail pembayaran |
| `payment_result` | enrollment_id | siswa: detail pendaftaran |
| `material` | class_id, material_id | materi kelas |
| `assignment` | class_id, assignment_id | detail tugas |
| `submission` | assignment_id | tutor: daftar pengumpulan |
| `grade` | assignment_id | siswa: detail tugas dan nilai |
| `announcement` | announcement_id | detail pengumuman |
| `session` | class_id, session_id | jadwal bimbingan |
| `deadline` | assignment_id | detail tugas |

### F16 Forum Firestore

Pesan disimpan di `classes/{classId}/messages/{auto id}` dengan tepat lima field: `senderId` (uid Firebase), `senderName`, `senderRole` (`tutor` atau `siswa`), `text` (1 sampai 2000 karakter), dan `createdAt` (`FieldValue.serverTimestamp()`). Aturan di `firestore.rules` menolak field lain dan menolak pengirim yang bukan anggota kelas. Dokumen anggota `classes/{classId}/members/{uid}` dibuat dan dihapus oleh backend, klien tidak boleh menulisnya.
