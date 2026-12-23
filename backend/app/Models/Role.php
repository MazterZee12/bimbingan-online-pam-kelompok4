<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Role extends Model
{
    protected $guarded = [];

    private static array $ids = [];

    /** Ambil id role dari nama (admin, tutor, siswa) dengan cache sederhana. */
    public static function idOf(string $name): int
    {
        return self::$ids[$name] ??= (int) static::query()->where('name', $name)->value('id');
    }
}
