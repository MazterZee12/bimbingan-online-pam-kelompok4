<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Assignment;
use App\Models\Enrollment;
use App\Models\Submission;
use App\Models\User;
use App\Services\Notifier;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

// F09: pengumpulan tugas (siswa), F10: daftar pengumpulan (tutor)
class SubmissionController extends Controller
{
    public function __construct(private Notifier $notifier)
    {
    }

    // F09: kumpulkan atau ubah jawaban. Perubahan hanya boleh sebelum tenggat dan sebelum dinilai.
    public function store(Request $request, Assignment $assignment)
    {
        $user = $request->user();
        $class = $assignment->classRoom;
        abort_unless($user->isActiveStudentOf($class), 403, 'Anda belum menjadi peserta aktif kelas ini.');

        $data = $request->validate([
            'file' => 'required|file|mimes:pdf,doc,docx,jpg,jpeg,png,zip|max:10240',
            'note' => 'nullable|string|max:1000',
        ]);

        $late = now()->greaterThan($assignment->deadline);
        $existing = Submission::where('assignment_id', $assignment->id)->where('user_id', $user->id)->first();

        if ($existing) {
            abort_if($late, 422, 'Tenggat sudah lewat, pengumpulan tidak dapat diubah.');
            abort_if($existing->grade()->exists(), 422, 'Tugas sudah dinilai dan tidak dapat diubah.');
            Storage::disk('local')->delete($existing->file_path);
        }

        $file = $request->file('file');
        $path = $file->store("submissions/{$assignment->id}", 'local');

        $submission = Submission::updateOrCreate(
            ['assignment_id' => $assignment->id, 'user_id' => $user->id],
            [
                'file_path' => $path,
                'file_name' => $file->getClientOriginalName(),
                'note' => $data['note'] ?? null,
                'is_late' => $late,
                'submitted_at' => now(),
            ]
        );

        $this->notifier->toUsers([$class->tutor_id], 'Pengumpulan tugas', "{$user->name} mengumpulkan {$assignment->title}", [
            'type' => 'submission',
            'assignment_id' => $assignment->id,
        ]);

        return $this->ok(
            $submission->load('grade'),
            $existing ? 200 : 201,
            $late ? 'Tugas terkumpul dan ditandai terlambat.' : 'Tugas berhasil dikumpulkan.'
        );
    }

    // F09: pengumpulan milik siswa sendiri (null bila belum ada)
    public function mine(Request $request, Assignment $assignment)
    {
        $user = $request->user();
        abort_unless($user->isActiveStudentOf($assignment->classRoom), 403, 'Anda belum menjadi peserta aktif kelas ini.');

        return $this->ok(
            Submission::with('grade')->where('assignment_id', $assignment->id)->where('user_id', $user->id)->first()
        );
    }

    // F10: daftar pengumpulan per tugas beserta siswa yang belum mengumpulkan
    public function index(Request $request, Assignment $assignment)
    {
        $class = $assignment->classRoom;
        $this->mustManage($request, $class);

        $submissions = $assignment->submissions()
            ->with(['user:id,name,email', 'grade'])
            ->orderBy('submitted_at')
            ->get();

        $missing = User::whereIn('id', Enrollment::activeStudentIds($class->id))
            ->whereNotIn('id', $submissions->pluck('user_id'))
            ->orderBy('name')
            ->get(['id', 'name', 'email']);

        return $this->ok(['submissions' => $submissions, 'not_submitted' => $missing]);
    }

    public function file(Request $request, Submission $submission)
    {
        $user = $request->user();
        $class = $submission->assignment->classRoom;
        abort_unless(
            (int) $submission->user_id === (int) $user->id || $user->managesClass($class),
            403,
            'Anda tidak memiliki akses.'
        );
        abort_unless(Storage::disk('local')->exists($submission->file_path), 404, 'File tidak ditemukan.');

        return Storage::disk('local')->download($submission->file_path, $submission->file_name);
    }
}
