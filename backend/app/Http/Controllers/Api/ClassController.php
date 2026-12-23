<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ClassRoom;
use App\Models\Enrollment;
use App\Models\Role;
use App\Models\User;
use App\Services\FirestoreSync;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class ClassController extends Controller
{
    public function __construct(private FirestoreSync $forum)
    {
    }

    // F03 dan F04: daftar kelas. Admin semua kelas, tutor kelas sendiri, siswa katalog kelas aktif.
    // Siswa dapat memakai ?mine=1 untuk melihat kelas yang sudah diikuti.
    public function index(Request $request)
    {
        $user = $request->user();

        $q = ClassRoom::with('tutor:id,name,email')
            ->withCount(['enrollments as seats_taken' => fn ($e) => $e->where('status', '!=', 'ditolak')]);

        if ($user->isTutor()) {
            $q->where('tutor_id', $user->id);
        } elseif ($user->isSiswa()) {
            $q->where('is_active', true);
            if ($request->boolean('mine')) {
                $q->whereHas('enrollments', fn ($e) => $e->where('user_id', $user->id)->where('status', 'aktif'));
            }
        }

        if ($request->filled('q')) {
            $s = '%'.$request->query('q').'%';
            $q->where(fn ($w) => $w->where('name', 'like', $s)->orWhere('subject', 'like', $s));
        }
        if ($request->filled('level')) {
            $q->where('level', $request->query('level'));
        }
        if ($request->filled('subject')) {
            $q->where('subject', $request->query('subject'));
        }

        $classes = $q->orderBy('name')->get();
        $mine = $user->isSiswa()
            ? Enrollment::where('user_id', $user->id)->get()->keyBy('class_id')
            : collect();

        $classes->each(function (ClassRoom $c) use ($mine) {
            $e = $mine->get($c->id);
            $c->setAttribute('seats_left', max(0, $c->quota - $c->seats_taken));
            $c->setAttribute('my_enrollment_id', $e?->id);
            $c->setAttribute('my_enrollment_status', $e?->status);
        });

        return $this->ok($classes);
    }

    public function show(Request $request, ClassRoom $class)
    {
        $user = $request->user();
        $mine = null;

        if ($user->isTutor()) {
            abort_unless($user->managesClass($class), 403, 'Ini bukan kelas Anda.');
        }
        if ($user->isSiswa()) {
            $mine = Enrollment::where('user_id', $user->id)->where('class_id', $class->id)->first();
            abort_unless($class->is_active || $mine, 404);
        }

        $class->load('tutor:id,name,email');
        $class->loadCount(['enrollments as seats_taken' => fn ($e) => $e->where('status', '!=', 'ditolak')]);
        $class->setAttribute('seats_left', max(0, $class->quota - $class->seats_taken));
        $class->setAttribute('my_enrollment_id', $mine?->id);
        $class->setAttribute('my_enrollment_status', $mine?->status);

        return $this->ok($class);
    }

    // Peserta aktif sebuah kelas (admin dan tutor pengampu)
    public function students(Request $request, ClassRoom $class)
    {
        $this->mustManage($request, $class);

        $students = User::whereIn('id', Enrollment::activeStudentIds($class->id))
            ->orderBy('name')
            ->get(['id', 'name', 'email', 'phone', 'photo_url']);

        return $this->ok($students);
    }

    // F03: tambah kelas (admin)
    public function store(Request $request)
    {
        $class = ClassRoom::create($request->validate($this->rules()))->refresh();
        $this->forum->addMember($class->id, $class->tutor_id);

        return $this->ok($class->load('tutor:id,name,email'), 201);
    }

    // F03: ubah kelas (admin)
    public function update(Request $request, ClassRoom $class)
    {
        $oldTutorId = $class->tutor_id;
        $class->update($request->validate($this->rules(true)));

        if ((int) $class->tutor_id !== (int) $oldTutorId) {
            $this->forum->removeMember($class->id, $oldTutorId);
            $this->forum->addMember($class->id, $class->tutor_id);
        }

        return $this->ok($class->fresh('tutor:id,name,email'));
    }

    // F03: hapus kelas (admin). Kelas yang sudah punya pendaftar sebaiknya dinonaktifkan.
    public function destroy(ClassRoom $class)
    {
        abort_if($class->enrollments()->exists(), 409, 'Kelas sudah memiliki pendaftar. Nonaktifkan kelas, jangan dihapus.');

        $class->delete();

        return $this->ok(null, 200, 'Kelas dihapus.');
    }

    private function rules(bool $partial = false): array
    {
        $rules = [
            'name' => ['required', 'string', 'max:150'],
            'subject' => ['required', 'string', 'max:100'],
            'level' => ['required', 'string', 'max:50'],
            'description' => ['nullable', 'string', 'max:5000'],
            'tutor_id' => ['required', Rule::exists('users', 'id')->where('role_id', Role::idOf('tutor'))],
            'schedule' => ['nullable', 'string', 'max:255'],
            'quota' => ['required', 'integer', 'min:1', 'max:1000'],
            'fee' => ['required', 'numeric', 'min:0'],
            'is_active' => ['sometimes', 'boolean'],
        ];

        if ($partial) {
            foreach ($rules as $key => $rule) {
                $rules[$key] = array_merge(['sometimes'], $rule);
            }
        }

        return $rules;
    }
}
