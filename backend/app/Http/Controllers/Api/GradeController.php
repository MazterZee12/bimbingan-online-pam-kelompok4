<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Grade;
use App\Models\Submission;
use App\Services\Notifier;
use Illuminate\Http\Request;

// F10: penilaian tugas (tutor)
class GradeController extends Controller
{
    public function __construct(private Notifier $notifier)
    {
    }

    public function upsert(Request $request, Submission $submission)
    {
        $assignment = $submission->assignment;
        $user = $this->mustManage($request, $assignment->classRoom);

        $data = $request->validate([
            'score' => 'required|numeric|min:0|max:100',
            'feedback' => 'nullable|string|max:2000',
        ]);

        $grade = Grade::updateOrCreate(
            ['submission_id' => $submission->id],
            [
                'score' => $data['score'],
                'feedback' => $data['feedback'] ?? null,
                'graded_by' => $user->id,
                'graded_at' => now(),
            ]
        );

        $this->notifier->toUsers([$submission->user_id], 'Nilai tugas terbit', "{$assignment->title}: {$grade->score}", [
            'type' => 'grade',
            'assignment_id' => $assignment->id,
        ]);

        return $this->ok($grade, 200, 'Nilai tersimpan.');
    }
}
