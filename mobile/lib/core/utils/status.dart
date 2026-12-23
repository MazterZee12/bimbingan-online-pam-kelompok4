enum Tone { success, warning, error, info, neutral, indigo }

class StatusInfo {
  const StatusInfo(this.label, this.tone);
  final String label;
  final Tone tone;
}

/// Pemetaan status backend ke label dan warna lencana.
class Status {
  static StatusInfo enrollment(String? s) => switch (s) {
        'aktif' => const StatusInfo('Aktif', Tone.success),
        'menunggu_pembayaran' => const StatusInfo('Menunggu pembayaran', Tone.warning),
        'menunggu_verifikasi' => const StatusInfo('Menunggu verifikasi', Tone.info),
        'ditolak' => const StatusInfo('Ditolak', Tone.error),
        _ => const StatusInfo('Belum terdaftar', Tone.neutral),
      };

  static StatusInfo payment(String? s) => switch (s) {
        'disetujui' => const StatusInfo('Disetujui', Tone.success),
        'menunggu_verifikasi' => const StatusInfo('Menunggu verifikasi', Tone.warning),
        'ditolak' => const StatusInfo('Ditolak', Tone.error),
        _ => const StatusInfo('Belum ada', Tone.neutral),
      };

  static StatusInfo classActive(bool active) =>
      active ? const StatusInfo('Aktif', Tone.success) : const StatusInfo('Nonaktif', Tone.neutral);

  static StatusInfo userActive(bool active) =>
      active ? const StatusInfo('Aktif', Tone.success) : const StatusInfo('Nonaktif', Tone.error);

  static StatusInfo submission({required bool submitted, required bool late, required bool graded, required bool overdue}) {
    if (graded) return const StatusInfo('Sudah dinilai', Tone.success);
    if (submitted && late) return const StatusInfo('Terlambat', Tone.warning);
    if (submitted) return const StatusInfo('Terkumpul', Tone.info);
    if (overdue) return const StatusInfo('Lewat tenggat', Tone.error);
    return const StatusInfo('Belum dikumpulkan', Tone.neutral);
  }

  static String roleLabel(String role) => switch (role) {
        'admin' => 'Admin',
        'tutor' => 'Tutor',
        'siswa' => 'Siswa',
        _ => role,
      };
}
