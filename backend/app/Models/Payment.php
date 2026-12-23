<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Payment extends Model
{
    protected $guarded = [];

    protected $hidden = ['proof_path'];

    protected $appends = ['proof_url'];

    protected $casts = [
        'amount' => 'float',
        'verified_at' => 'datetime',
    ];

    public function getProofUrlAttribute(): string
    {
        return url("/api/payments/{$this->id}/proof");
    }

    public function enrollment(): BelongsTo
    {
        return $this->belongsTo(Enrollment::class);
    }

    public function verifier(): BelongsTo
    {
        return $this->belongsTo(User::class, 'verified_by');
    }
}
