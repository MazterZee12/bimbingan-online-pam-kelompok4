<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasOne;

class Submission extends Model
{
    protected $guarded = [];

    protected $hidden = ['file_path'];

    protected $appends = ['file_url'];

    protected $casts = [
        'is_late' => 'boolean',
        'submitted_at' => 'datetime',
    ];

    public function getFileUrlAttribute(): string
    {
        return url("/api/submissions/{$this->id}/file");
    }

    public function assignment(): BelongsTo
    {
        return $this->belongsTo(Assignment::class);
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function grade(): HasOne
    {
        return $this->hasOne(Grade::class);
    }
}
