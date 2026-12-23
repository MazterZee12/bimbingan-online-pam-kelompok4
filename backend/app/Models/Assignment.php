<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Assignment extends Model
{
    protected $guarded = [];

    protected $hidden = ['attachment_path'];

    protected $appends = ['attachment_url'];

    protected $casts = [
        'deadline' => 'datetime',
        'weight' => 'float',
    ];

    public function getAttachmentUrlAttribute(): ?string
    {
        return $this->attachment_path ? url("/api/assignments/{$this->id}/attachment") : null;
    }

    public function classRoom(): BelongsTo
    {
        return $this->belongsTo(ClassRoom::class, 'class_id');
    }

    public function submissions(): HasMany
    {
        return $this->hasMany(Submission::class);
    }
}
