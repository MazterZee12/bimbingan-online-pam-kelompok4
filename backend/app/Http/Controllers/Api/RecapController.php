<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ClassRoom;
use App\Models\Enrollment;
use App\Models\Submission;
use App\Models\User;
use App\Services\GradeCalculator;
use Barryvdh\DomPDF\Facade\Pdf;
use Illuminate\Http\Request;
use Illuminate\Support\Collection;
use Illuminate\Support\Str;

// F13: rekap nilai (tutor dan siswa)
class RecapController extends Controller
{
    // Ringkasan nilai akhir siswa di semua kelas yang diikuti (untuk dashboard siswa)
    public function index(Request $request)
    {
        $user = $request->user();
        $classes = ClassRoom::whereIn('id', $user->activeClassIds())->orderBy('name')->get(['id', 'name', 'subject']);

        $rows = $classes->map(function (ClassRoom $class) use ($user) {
            $recap = $this->build($class, collect([$user]));

            return [
                'class_id' => $class->id,
                'class_name' => $class->name,
                'subject' => $class->subject,
                'summary' => $recap['students'][0]['summary'],
            ];
        });

        return $this->ok($rows->values());
    }

    // Tutor dan admin melihat semua siswa kelas, siswa hanya melihat dirinya sendiri.
    // items berurutan menurut tenggat sehingga bisa langsung dipakai untuk grafik perkembangan.
    public function show(Request $request, ClassRoom $class)
    {
        return $this->ok($this->payload($request, $class));
    }

    public function pdf(Request $request, ClassRoom $class)
    {
        $data = $this->payload($request, $class);

        return Pdf::loadView('pdf.recap', ['data' => $data])
            ->setPaper('a4', 'landscape')
            ->download('rekap-nilai-'.Str::slug($class->name).'.pdf');
    }

    private function payload(Request $request, ClassRoom $class): array
    {
        $user = $this->mustAccess($request, $class);

        $students = $user->managesClass($class)
            ? User::whereIn('id', Enrollment::activeStudentIds($class->id))->orderBy('name')->get(['id', 'name', 'email'])
            : collect([$user]);

        return $this->build($class, $students);
    }

    private function build(ClassRoom $class, Collection $students): array
    {
        $assignments = $class->assignments()->orderBy('deadline')->get(['id', 'title', 'weight', 'deadline']);

        $subs = Submission::with('grade')
            ->whereIn('assignment_id', $assignments->pluck('id'))
            ->whereIn('user_id', $students->pluck('id'))
            ->get()
            ->groupBy('user_id');

        $rows = $students->map(function ($student) use ($assignments, $subs) {
            $mine = ($subs->get($student->id) ?? collect())->keyBy('assignment_id');

            $items = $assignments->map(function ($a) use ($mine) {
                $sub = $mine->get($a->id);

                return [
                    'assignment_id' => $a->id,
                    'title' => $a->title,
                    'weight' => (float) $a->weight,
                    'submitted' => $sub !== null,
                    'is_late' => (bool) ($sub?->is_late),
                    'score' => $sub?->grade?->score,
                    'feedback' => $sub?->grade?->feedback,
                ];
            })->values()->all();

            return [
                'student' => ['id' => $student->id, 'name' => $student->name, 'email' => $student->email],
                'items' => $items,
                'summary' => GradeCalculator::summarize($items),
            ];
        })->values()->all();

        return [
            'class' => ['id' => $class->id, 'name' => $class->name, 'subject' => $class->subject],
            'assignments' => $assignments,
            'students' => $rows,
        ];
    }
}
