<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Announcement;
use App\Models\ClassRoom;
use App\Models\Enrollment;
use App\Models\User;
use App\Services\Notifier;
use Illuminate\Http\Request;

// F11: kelola pengumuman (admin umum, tutor per kelas), F12: lihat pengumuman (siswa)
class AnnouncementController extends Controller
{
    public function __construct(private Notifier $notifier)
    {
    }

    public function index(Request $request)
    {
        $user = $request->user();
        $q = Announcement::with(['author:id,name', 'classRoom:id,name'])->latest();

        if ($user->isSiswa()) {
            $ids = $user->activeClassIds();
            $q->where(fn ($w) => $w->whereNull('class_id')->orWhereIn('class_id', $ids));
        } elseif ($user->isTutor()) {
            $ids = ClassRoom::where('tutor_id', $user->id)->pluck('id');
            $q->where(fn ($w) => $w->whereNull('class_id')->orWhereIn('class_id', $ids));
        }

        if ($request->filled('class_id')) {
            $q->where('class_id', $request->query('class_id'));
        }
        if ($request->query('scope') === 'general') {
            $q->whereNull('class_id');
        }

        return $this->ok($q->get());
    }

    public function show(Request $request, Announcement $announcement)
    {
        $user = $request->user();
        $allowed = $user->isAdmin() || $announcement->class_id === null || $user->canAccessClass($announcement->classRoom);
        abort_unless($allowed, 403, 'Anda tidak memiliki akses.');

        return $this->ok($announcement->load(['author:id,name', 'classRoom:id,name']));
    }

    public function store(Request $request)
    {
        $user = $request->user();
        $data = $request->validate([
            'class_id' => 'nullable|integer|exists:classes,id',
            'title' => 'required|string|max:200',
            'body' => 'required|string|max:5000',
        ]);

        $class = null;
        if (! empty($data['class_id'])) {
            $class = ClassRoom::findOrFail($data['class_id']);
            abort_unless($user->managesClass($class), 403, 'Anda tidak mengelola kelas ini.');
        } else {
            abort_unless($user->isAdmin(), 403, 'Hanya admin yang dapat membuat pengumuman umum.');
        }

        $announcement = Announcement::create([
            'class_id' => $class?->id,
            'author_id' => $user->id,
            'title' => $data['title'],
            'body' => $data['body'],
        ]);

        // F15: notifikasi ke peserta kelas, atau ke semua pengguna aktif untuk pengumuman umum
        if ($class) {
            $targets = Enrollment::activeStudentIds($class->id)->push($class->tutor_id);
        } else {
            $targets = User::where('is_active', true)->pluck('id');
        }
        $this->notifier->toUsers($targets->reject(fn ($id) => (int) $id === (int) $user->id), 'Pengumuman: '.$announcement->title, mb_substr($announcement->body, 0, 100), [
            'type' => 'announcement',
            'announcement_id' => $announcement->id,
        ]);

        return $this->ok($announcement->load(['author:id,name', 'classRoom:id,name']), 201);
    }

    public function update(Request $request, Announcement $announcement)
    {
        $this->authorizeManage($request->user(), $announcement);

        $data = $request->validate([
            'title' => 'sometimes|required|string|max:200',
            'body' => 'sometimes|required|string|max:5000',
        ]);
        $announcement->update($data);

        return $this->ok($announcement->fresh(['author:id,name', 'classRoom:id,name']));
    }

    public function destroy(Request $request, Announcement $announcement)
    {
        $this->authorizeManage($request->user(), $announcement);
        $announcement->delete();

        return $this->ok(null, 200, 'Pengumuman dihapus.');
    }

    private function authorizeManage(User $user, Announcement $announcement): void
    {
        if ($user->isAdmin()) {
            return;
        }

        abort_unless(
            $announcement->class_id !== null && $user->managesClass($announcement->classRoom),
            403,
            'Anda tidak dapat mengubah pengumuman ini.'
        );
    }
}
