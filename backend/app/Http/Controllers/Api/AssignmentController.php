<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Assignment;
use App\Models\ClassRoom;
use App\Models\Enrollment;
use App\Services\Notifier;
use Illuminate\Http\Request;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\Storage;

// F08: kelola tugas (tutor), daftar tugas untuk siswa (F09)
class AssignmentController extends Controller
{
    public function __construct(private Notifier $notifier)
    {
    }

    // Tutor melihat jumlah pengumpulan, siswa melihat status pengumpulan dan nilainya sendiri
    public function index(Request $request, ClassRoom $class)
    {
        $user = $this->mustAccess($request, $class);
        $q = $class->assignments()->orderBy('deadline');

        if ($user->isSiswa()) {
            $q->with(['submissions' => fn ($s) => $s->where('user_id', $user->id)->with('grade')]);
        } else {
            $q->withCount(['submissions', 'submissions as graded_count' => fn ($s) => $s->whereHas('grade')]);
        }

        $items = $q->get()->map(function (Assignment $a) use ($user) {
            if ($user->isSiswa()) {
                $a->setRelation('my_submission', $a->submissions->first());
                $a->unsetRelation('submissions');
            }

            return $a;
        });

        return $this->ok($items);
    }

    public function show(Request $request, Assignment $assignment)
    {
        $user = $this->mustAccess($request, $assignment->classRoom);

        if ($user->isSiswa()) {
            $assignment->setRelation(
                'my_submission',
                $assignment->submissions()->where('user_id', $user->id)->with('grade')->first()
            );
        }

        return $this->ok($assignment);
    }

    public function store(Request $request, ClassRoom $class)
    {
        $this->mustManage($request, $class);
        $data = $request->validate($this->rules());

        $attrs = Arr::except($data, ['attachment']);
        $attrs['deadline'] = $this->toAppTime($data['deadline']);
        $attrs['weight'] = $data['weight'] ?? 10;

        if ($request->hasFile('attachment')) {
            $file = $request->file('attachment');
            $attrs['attachment_path'] = $file->store("assignments/{$class->id}", 'local');
            $attrs['attachment_name'] = $file->getClientOriginalName();
        }

        $assignment = $class->assignments()->create($attrs);

        $this->notifier->toUsers(Enrollment::activeStudentIds($class->id), 'Tugas baru', "{$assignment->title} ({$class->name})", [
            'type' => 'assignment',
            'class_id' => $class->id,
            'assignment_id' => $assignment->id,
        ]);

        return $this->ok($assignment, 201);
    }

    // POST multipart atau PUT JSON
    public function update(Request $request, Assignment $assignment)
    {
        $this->mustManage($request, $assignment->classRoom);
        $data = $request->validate($this->rules(true));

        $attrs = Arr::except($data, ['attachment']);
        if (isset($data['deadline'])) {
            $attrs['deadline'] = $this->toAppTime($data['deadline']);
        }
        if ($request->hasFile('attachment')) {
            if ($assignment->attachment_path) {
                Storage::disk('local')->delete($assignment->attachment_path);
            }
            $file = $request->file('attachment');
            $attrs['attachment_path'] = $file->store("assignments/{$assignment->class_id}", 'local');
            $attrs['attachment_name'] = $file->getClientOriginalName();
        }

        $assignment->update($attrs);

        return $this->ok($assignment->fresh());
    }

    public function destroy(Request $request, Assignment $assignment)
    {
        $this->mustManage($request, $assignment->classRoom);

        if ($assignment->attachment_path) {
            Storage::disk('local')->delete($assignment->attachment_path);
        }
        foreach ($assignment->submissions as $submission) {
            Storage::disk('local')->delete($submission->file_path);
        }
        $assignment->delete();

        return $this->ok(null, 200, 'Tugas dihapus.');
    }

    public function attachment(Request $request, Assignment $assignment)
    {
        $this->mustAccess($request, $assignment->classRoom);
        abort_unless(
            $assignment->attachment_path && Storage::disk('local')->exists($assignment->attachment_path),
            404,
            'Lampiran tidak ditemukan.'
        );

        return Storage::disk('local')->download($assignment->attachment_path, $assignment->attachment_name);
    }

    private function rules(bool $partial = false): array
    {
        $sometimes = $partial ? ['sometimes'] : [];

        return [
            'title' => array_merge($sometimes, ['required', 'string', 'max:200']),
            'instruction' => ['nullable', 'string', 'max:10000'],
            'deadline' => array_merge($sometimes, ['required', 'date']),
            'weight' => ['nullable', 'numeric', 'min:0', 'max:100'],
            'attachment' => ['nullable', 'file', 'mimes:pdf,jpg,jpeg,png,doc,docx,ppt,pptx,zip', 'max:10240'],
        ];
    }
}
