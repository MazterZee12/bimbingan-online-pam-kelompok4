<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Announcement;
use App\Models\Assignment;
use App\Models\ClassRoom;
use App\Models\Enrollment;
use App\Models\Grade;
use App\Models\Payment;
use App\Models\Role;
use App\Models\Submission;
use App\Models\TutoringSession;
use App\Models\User;
use Illuminate\Http\Request;

// Bonus: ringkasan untuk halaman dashboard tiap role
class DashboardController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();

        return $this->ok(match (true) {
            $user->isAdmin() => $this->admin(),
            $user->isTutor() => $this->tutor($user),
            default => $this->siswa($user),
        });
    }

    private function admin(): array
    {
        $roleNames = Role::pluck('name', 'id');
        $users = User::selectRaw('role_id, count(*) as total')->groupBy('role_id')->pluck('total', 'role_id');
        $since = now()->subDays(7);

        return [
            'role' => 'admin',
            'users' => $roleNames->mapWithKeys(fn ($name, $id) => [$name => (int) ($users[$id] ?? 0)]),
            'classes' => ClassRoom::count(),
            'active_enrollments' => Enrollment::where('status', 'aktif')->count(),
            'pending_payments' => Payment::where('status', 'menunggu_verifikasi')->count(),
            'stats_7d' => [
                'new_users' => User::where('created_at', '>=', $since)->count(),
                'new_enrollments' => Enrollment::where('created_at', '>=', $since)->count(),
                'submissions' => Submission::where('submitted_at', '>=', $since)->count(),
            ],
            'recent_payments' => Payment::with(['enrollment.user:id,name', 'enrollment.classRoom:id,name'])->latest()->limit(5)->get(),
            'recent_users' => User::with('role')->latest()->limit(5)->get(),
        ];
    }

    private function tutor(User $user): array
    {
        $classIds = ClassRoom::where('tutor_id', $user->id)->pluck('id');

        return [
            'role' => 'tutor',
            'classes' => $classIds->count(),
            'students' => Enrollment::whereIn('class_id', $classIds)->where('status', 'aktif')->distinct()->count('user_id'),
            'to_grade' => Submission::whereHas('assignment', fn ($q) => $q->whereIn('class_id', $classIds))->doesntHave('grade')->count(),
            'upcoming_sessions' => TutoringSession::with('classRoom:id,name')
                ->whereIn('class_id', $classIds)->where('ends_at', '>=', now())->orderBy('starts_at')->limit(5)->get(),
            'recent_submissions' => Submission::with(['user:id,name', 'assignment:id,title,class_id', 'assignment.classRoom:id,name', 'grade'])
                ->whereHas('assignment', fn ($q) => $q->whereIn('class_id', $classIds))
                ->latest('submitted_at')->limit(5)->get(),
        ];
    }

    private function siswa(User $user): array
    {
        $classIds = $user->activeClassIds();

        $dueSoon = Assignment::with('classRoom:id,name')
            ->whereIn('class_id', $classIds)
            ->whereBetween('deadline', [now(), now()->addDays(7)])
            ->whereDoesntHave('submissions', fn ($q) => $q->where('user_id', $user->id))
            ->orderBy('deadline')
            ->get();

        $grades = Grade::whereHas('submission', fn ($q) => $q->where('user_id', $user->id));
        $average = (clone $grades)->avg('score');

        $announcements = Announcement::with(['author:id,name', 'classRoom:id,name'])
            ->where(fn ($w) => $w->whereNull('class_id')->orWhereIn('class_id', $classIds))
            ->latest()->limit(3)->get();

        return [
            'role' => 'siswa',
            'classes' => $classIds->count(),
            'due_soon' => $dueSoon,
            'grade_summary' => [
                'average_score' => $average === null ? null : round((float) $average, 2),
                'graded_count' => $grades->count(),
            ],
            'upcoming_sessions' => TutoringSession::with('classRoom:id,name')
                ->whereIn('class_id', $classIds)->where('ends_at', '>=', now())->orderBy('starts_at')->limit(5)->get(),
            'latest_announcements' => $announcements,
            'recent_activity' => Submission::with(['assignment:id,title,class_id', 'grade'])
                ->where('user_id', $user->id)->latest('submitted_at')->limit(5)->get(),
        ];
    }
}
