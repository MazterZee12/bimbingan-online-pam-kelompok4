# Pemetaan fungsi ke API

Semua endpoint berasal dari `docs/API_CONTRACT.md` backend. Tidak ada endpoint yang dikarang di sisi Flutter.

| Fungsi | Service Flutter | Endpoint |
|---|---|---|
| F01 Login | `AuthApi.login`, `FirebaseAuthService` | `POST /auth/login` |
| F01 Profil | `AuthApi.me`, `updateMe` | `GET, PUT /me` |
| F02 Kelola pengguna | `UserApi` | `GET, POST /admin/users`, `GET, PUT /admin/users/{id}`, `PATCH /admin/users/{id}/active` |
| F03 Kelola kelas | `ClassApi` | `POST, PUT, DELETE /admin/classes`, `GET /classes`, `GET /classes/{id}`, `GET /classes/{id}/students` |
| F04 Pendaftaran dan pembayaran | `EnrollmentApi`, `ClassApi`, `PaymentApi.mine` | `POST /classes/{id}/enroll`, `GET /enrollments`, `GET /enrollments/{id}`, `POST /enrollments/{id}/payment`, `GET /payments` |
| F05 Verifikasi pembayaran | `PaymentApi` | `GET /admin/payments`, `GET /admin/payments/{id}`, `POST .../approve`, `POST .../reject`, `GET /payments/{id}/proof` |
| F06 Kelola materi | `MaterialApi` | `POST /classes/{id}/materials`, `POST /materials/{id}`, `DELETE /materials/{id}` |
| F07 Materi dan unduhan offline | `MaterialApi.list`, `DownloadService`, `OfflineDb` | `GET /classes/{id}/materials`, `GET /materials/{id}/download` |
| F08 Kelola tugas | `AssignmentApi` | `POST /classes/{id}/assignments`, `POST /assignments/{id}`, `DELETE /assignments/{id}` |
| F09 Pengumpulan tugas | `AssignmentApi.submit` | `GET /classes/{id}/assignments`, `GET /assignments/{id}`, `POST /assignments/{id}/submissions` |
| F10 Penilaian | `AssignmentApi.board`, `grade` | `GET /assignments/{id}/submissions`, `PUT /submissions/{id}/grade` |
| F11 Kelola pengumuman | `AnnouncementApi` | `POST, PUT, DELETE /announcements` |
| F12 Lihat pengumuman | `AnnouncementApi.list`, `show` | `GET /announcements`, `GET /announcements/{id}` |
| F13 Rekap nilai | `RecapApi` | `GET /recap`, `GET /classes/{id}/recap`, `GET /classes/{id}/recap/pdf` |
| F14 Jadwal sesi | `SessionApi`, `CalendarService` | `GET /sessions`, `GET, POST /classes/{id}/sessions`, `PUT, DELETE /sessions/{id}` |
| F15 Notifikasi | `NotificationApi`, `PushService` | `GET /notifications`, `GET /notifications/unread-count`, `POST /notifications/{id}/read`, `POST /notifications/read-all`, `POST, DELETE /device-tokens` |
| F16 Forum | `ForumService` | Cloud Firestore, tanpa endpoint Laravel |
| Dashboard | `DashboardApi` | `GET /dashboard` |

Endpoint yang dipakai tetapi sengaja tidak ada: nomor rekening pembayaran. Backend tidak menyimpannya, sehingga teks petunjuk pembayaran ada di `AppConfig.paymentInstruction`.
