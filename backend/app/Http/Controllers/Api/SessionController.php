<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ClassRoom;
use App\Models\Enrollment;
use App\Models\TutoringSession;
use App\Services\Notifier;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

// F14: jadwal sesi bimbingan. Event Google Calendar dan tautan Meet dibuat di aplikasi Flutter,
// backend menyimpan jadwal, meet_link, dan google_event_id agar dapat dilihat tutor dan siswa.
class SessionController extends Controller
{
    public function __construct(private Notifier $notifier)
    {
    }

    // Semua sesi sesuai role. Tambahkan ?upcoming=1 untuk sesi yang belum selesai.
    public function index(Request $request)
    {
        $user = $request->user();
        $q = TutoringSession::with('classRoom:id,name')->orderBy('starts_at');

        if ($user->isTutor()) {
            $q->whereIn('class_id', ClassRoom::where('tutor_id', $user->id)->pluck('id'));
        } elseif ($user->isSiswa()) {
            $q->whereIn('class_id', $user->activeClassIds());
        }
        if ($request->boolean('upcoming')) {
            $q->where('ends_at', '>=', now());
        }

        return $this->ok($q->get());
    }

    public function byClass(Request $request, ClassRoom $class)
    {
        $this->mustAccess($request, $class);

        return $this->ok($class->tutoringSessions()->orderBy('starts_at')->get());
    }

    public function store(Request $request, ClassRoom $class)
    {
        $user = $this->mustManage($request, $class);
        $data = $request->validate($this->rules());

        $starts = $this->toAppTime($data['starts_at']);
        $ends = $this->toAppTime($data['ends_at']);
        $this->assertOrder($starts, $ends);

        $session = $class->tutoringSessions()->create([
            'title' => $data['title'],
            'description' => $data['description'] ?? null,
            'starts_at' => $starts,
            'ends_at' => $ends,
            'meet_link' => $data['meet_link'] ?? null,
            'google_event_id' => $data['google_event_id'] ?? null,
            'created_by' => $user->id,
        ]);

        $this->notifier->toUsers(Enrollment::activeStudentIds($class->id), 'Sesi bimbingan baru', "{$session->title} ({$class->name})", [
            'type' => 'session',
            'class_id' => $class->id,
            'session_id' => $session->id,
        ]);

        return $this->ok($session, 201);
    }

    public function update(Request $request, TutoringSession $tutoringSession)
    {
        $this->mustManage($request, $tutoringSession->classRoom);
        $data = $request->validate($this->rules(true));

        $starts = isset($data['starts_at']) ? $this->toAppTime($data['starts_at']) : $tutoringSession->starts_at;
        $ends = isset($data['ends_at']) ? $this->toAppTime($data['ends_at']) : $tutoringSession->ends_at;
        $this->assertOrder($starts, $ends);

        $data['starts_at'] = $starts;
        $data['ends_at'] = $ends;
        $tutoringSession->update($data);

        return $this->ok($tutoringSession->fresh());
    }

    public function destroy(Request $request, TutoringSession $tutoringSession)
    {
        $this->mustManage($request, $tutoringSession->classRoom);
        $tutoringSession->delete();

        return $this->ok(null, 200, 'Sesi dihapus.');
    }

    private function assertOrder($starts, $ends): void
    {
        if ($ends->lessThanOrEqualTo($starts)) {
            throw ValidationException::withMessages(['ends_at' => 'Waktu selesai harus setelah waktu mulai.']);
        }
    }

    private function rules(bool $partial = false): array
    {
        $sometimes = $partial ? ['sometimes'] : [];

        return [
            'title' => array_merge($sometimes, ['required', 'string', 'max:200']),
            'description' => ['nullable', 'string', 'max:2000'],
            'starts_at' => array_merge($sometimes, ['required', 'date']),
            'ends_at' => array_merge($sometimes, ['required', 'date']),
            'meet_link' => ['nullable', 'url', 'max:500'],
            'google_event_id' => ['nullable', 'string', 'max:255'],
        ];
    }
}
