<?php

namespace App\Console\Commands;

use App\Models\Assignment;
use App\Models\Enrollment;
use App\Models\Submission;
use App\Services\Notifier;
use Illuminate\Console\Command;

// F15: pengingat sehari sebelum tenggat tugas untuk siswa yang belum mengumpulkan
class SendDeadlineReminders extends Command
{
    protected $signature = 'reminders:deadlines';

    protected $description = 'Kirim pengingat tenggat tugas besok kepada siswa yang belum mengumpulkan';

    public function handle(Notifier $notifier): int
    {
        $tz = config('bimbingan.local_timezone');
        $start = now($tz)->addDay()->startOfDay()->utc();
        $end = now($tz)->addDay()->endOfDay()->utc();

        $assignments = Assignment::with('classRoom:id,name')->whereBetween('deadline', [$start, $end])->get();
        $sent = 0;

        foreach ($assignments as $assignment) {
            $submitted = Submission::where('assignment_id', $assignment->id)->pluck('user_id');
            $targets = Enrollment::activeStudentIds($assignment->class_id)->diff($submitted);

            $notifier->toUsers($targets, 'Tenggat tugas besok', "{$assignment->title} ({$assignment->classRoom->name})", [
                'type' => 'deadline',
                'assignment_id' => $assignment->id,
            ]);
            $sent += $targets->count();
        }

        $this->info("Pengingat diproses untuk {$sent} siswa pada {$assignments->count()} tugas.");

        return self::SUCCESS;
    }
}
