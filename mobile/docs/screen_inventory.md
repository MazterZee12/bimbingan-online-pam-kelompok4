# Inventaris layar

Semua teks antarmuka berbahasa Indonesia. Navigasi bawah mengikuti spesifikasi: Admin (Dashboard, Pengguna, Kelas, Pembayaran, Lainnya), Tutor (Beranda, Kelas, Tugas, Penilaian, Lainnya), Siswa (Beranda, Kelas, Tugas, Nilai, Profil).

## Autentikasi (F01)

| Layar | File | Keterangan |
|---|---|---|
| Splash | `screens/auth/splash_screen.dart` | Tampil saat sesi dipulihkan |
| Login | `screens/auth/login_screen.dart` | Email dan kata sandi, atau Google |
| Daftar | `screens/auth/register_screen.dart` | Akun baru berperan siswa, tutor dan admin memakai email yang didaftarkan admin |
| Gerbang role | `core/routing/app_gate.dart` | Memilih shell sesuai role dari backend |

## Siswa

| Layar | File | Fungsi |
|---|---|---|
| Shell | `screens/student/student_shell.dart` | Navigasi bawah dan halaman Profil |
| Beranda | `screens/student/student_dashboard_page.dart` | Ringkasan kelas, sesi, tugas, pengumuman, nilai, aktivitas |
| Kelas (kelas saya dan katalog) | `screens/student/student_classes_page.dart` | F04 |
| Tugas | `screens/student/student_assignments_page.dart` | F09, filter status |
| Nilai | `screens/student/student_grades_page.dart` | F13 |
| Pendaftaran dan pembayaran | `screens/student/my_enrollments_screen.dart` | F04 |
| Detail pendaftaran | `screens/student/enrollment_detail_screen.dart` | F04, alasan penolakan |
| Unggah bukti transfer | `screens/student/payment_upload_screen.dart` | F04 |

## Tutor

| Layar | File | Fungsi |
|---|---|---|
| Shell dan Lainnya | `screens/tutor/tutor_shell.dart` | Menu pengumuman, jadwal, rekap, notifikasi |
| Beranda | `screens/tutor/tutor_dashboard_page.dart` | Statistik, sesi, perlu dinilai, aktivitas, aksi cepat |
| Kelas | `screens/tutor/tutor_classes_page.dart` | Daftar kelas yang diampu |
| Tugas | `screens/tutor/tutor_assignments_page.dart` | F08 |
| Penilaian | `screens/tutor/tutor_grading_page.dart` | F10 |
| Pilih kelas rekap | `screens/tutor/recap_class_picker_screen.dart` | F13 |

## Admin

| Layar | File | Fungsi |
|---|---|---|
| Shell dan Lainnya | `screens/admin/admin_shell.dart` | Pengumuman dan notifikasi |
| Dashboard | `screens/admin/admin_dashboard_page.dart` | Statistik, aktivitas 7 hari, pembayaran terbaru |
| Pengguna | `screens/admin/admin_users_page.dart` | F02, cari dan filter role |
| Form dan detail pengguna | `screens/admin/user_form_screen.dart`, `user_detail_screen.dart` | F02, aktif dan nonaktif |
| Kelas | `screens/admin/admin_classes_page.dart` | F03 |
| Form kelas | `screens/admin/class_form_screen.dart` | F03 |
| Pembayaran | `screens/admin/admin_payments_page.dart` | F05, filter status |
| Detail pembayaran | `screens/admin/payment_detail_screen.dart` | F05, setujui atau tolak dengan catatan |

## Dipakai bersama

| Layar | File | Fungsi |
|---|---|---|
| Detail kelas bertab | `screens/shared/class_detail_screen.dart` | Tab menyesuaikan role dan status keanggotaan |
| Peserta | `screens/shared/students_tab.dart` | Admin dan tutor |
| Materi | `materials_tab.dart`, `material_detail_screen.dart`, `material_form_screen.dart` | F06, F07 |
| Tugas | `assignments_tab.dart`, `assignment_detail_screen.dart`, `assignment_form_screen.dart` | F08, F09 |
| Pengumpulan dan penilaian | `screens/shared/submissions_screen.dart` | F10 |
| Pengumuman | `announcements_screen.dart`, `announcement_form_screen.dart` | F11, F12 |
| Jadwal bimbingan | `schedule_screen.dart`, `session_detail_screen.dart`, `session_form_screen.dart` | F14 |
| Rekap nilai | `screens/shared/recap_screen.dart` | F13, ekspor PDF |
| Profil dan menu | `more_page.dart`, `profile_edit_sheet.dart` | Ubah profil, keluar |
| Notifikasi | `features/notifications/notifications_screen.dart` | F15 |
| Forum diskusi | `features/forum/forum_body.dart` | F16 |
| Materi offline | `features/offline_materials/offline_materials_screen.dart` | F07 SQLite |
