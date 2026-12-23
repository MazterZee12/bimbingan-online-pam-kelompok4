# Design system

Gaya: Modern Minimal Professional Education, Light Mode. Dark Mode belum dikerjakan sesuai urutan di master prompt (setelah fungsi utama berjalan).

Catatan referensi: screenshot atau file Figma Edumy tidak disertakan, sehingga tata letak mengikuti spesifikasi tertulis (kartu putih membulat, header biru tua pada dashboard, aksen indigo, lencana status, bottom navigation). Jika screenshot tersedia, sesuaikan di `core/widgets` dan layar dashboard.

## Warna (`core/theme/app_colors.dart`)

| Nama | Nilai | Pemakaian |
|---|---|---|
| Navy | `#172554` | Header dashboard, splash |
| Indigo | `#4F46E5` | Tombol utama, ikon aktif, tautan |
| Background | `#F8FAFC` | Latar layar |
| Surface | `#FFFFFF` | Kartu, input |
| Teks utama | `#0F172A` | Judul dan isi |
| Teks sekunder | `#64748B` | Keterangan |
| Border | `#E2E8F0` | Garis kartu dan input |
| Sukses, Peringatan, Error, Info | `#16A34A`, `#F59E0B`, `#DC2626`, `#2563EB` | Lencana dan pesan status |

Warna lembut memakai alpha tetap (misalnya `indigoSoft`) agar tidak bergantung pada `withOpacity` yang sudah usang.

## Tipografi (`core/theme/app_text.dart`)

Poppins dibundel di `assets/fonts` (Regular, Medium, SemiBold, Bold) sehingga tidak butuh internet.

| Gaya | Ukuran dan berat |
|---|---|
| Heading | 22, 600 |
| Title | 18, 600 |
| Section title | 16, 600 |
| Body | 14, 400 |
| Caption | 12, 400 |
| Label | 12, 500 |
| Button | 14, 600 |

## Komponen (`core/widgets`)

| Komponen | File |
|---|---|
| Tombol (utama, sekunder, bahaya, teks) | `app_button.dart` |
| Kartu radius 14 dengan bayangan halus | `app_card.dart` |
| Input dengan label, validasi, kolom kata sandi | `app_text_field.dart` |
| Lencana status | `status_badge.dart`, `core/utils/status.dart` |
| Skeleton, keadaan kosong, keadaan error | `state_views.dart` |
| Pemuat data generik (loading, error, kosong, tarik untuk muat ulang) | `async_view.dart` |
| Header dashboard dan lonceng notifikasi | `dashboard_header.dart`, `notification_bell.dart` |
| Bottom navigation dengan halaman dimuat saat pertama dibuka | `app_shell.dart` |
| Dialog konfirmasi dan dialog isian | `confirm_dialog.dart` |
| Bottom sheet pilihan (pengganti dropdown) | `pick_sheet.dart` |
| Pemilih file, kamera, galeri | `file_pick.dart`, `file_field.dart` |
| Grafik batang sederhana | `bar_chart_mini.dart` |

## Aturan

1. Komponen dibangun langsung di widget, bukan lewat component theme, agar kebal terhadap perubahan nama kelas theme antar versi Flutter.
2. Tanpa gradient, tanpa bayangan tebal, tanpa dekorasi yang tidak berfungsi.
3. Setiap daftar memiliki skeleton, keadaan kosong, dan keadaan error dengan tombol coba lagi.
4. Tindakan penghapusan dan keputusan penting selalu meminta konfirmasi.
