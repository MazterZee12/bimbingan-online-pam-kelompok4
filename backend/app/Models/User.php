<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Support\Collection;

class User extends Authenticatable
{
    protected $guarded = [];

    protected $hidden = ['firebase_uid'];

    protected $casts = ['is_active' => 'boolean'];

    public function role(): BelongsTo
    {
        return $this->belongsTo(Role::class);
    }

    public function roleName(): ?string
    {
        return $this->role?->name;
    }

    public function isAdmin(): bool
    {
        return $this->roleName() === 'admin';
    }

    public function isTutor(): bool
    {
        return $this->roleName() === 'tutor';
    }

    public function isSiswa(): bool
    {
        return $this->roleName() === 'siswa';
    }

    /** Admin mengelola semua kelas, tutor hanya kelas yang diampu. */
    public function managesClass(ClassRoom $class): bool
    {
        return $this->isAdmin() || ($this->isTutor() && (int) $class->tutor_id === (int) $this->id);
    }

    public function isActiveStudentOf(ClassRoom $class): bool
    {
        return Enrollment::where('user_id', $this->id)
            ->where('class_id', $class->id)
            ->where('status', 'aktif')
            ->exists();
    }

    public function canAccessClass(ClassRoom $class): bool
    {
        return $this->managesClass($class) || $this->isActiveStudentOf($class);
    }

    public function activeClassIds(): Collection
    {
        return Enrollment::where('user_id', $this->id)->where('status', 'aktif')->pluck('class_id');
    }
}
