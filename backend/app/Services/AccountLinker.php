<?php

namespace App\Services;

use App\Models\Role;
use App\Models\User;
use Illuminate\Support\Str;

/** Memetakan claims Firebase ke baris tabel users (F01). */
class AccountLinker
{
    public function __construct(private FirestoreSync $forum)
    {
    }

    public function resolve(array $claims): User
    {
        $uid = $claims['sub'];
        $email = isset($claims['email']) ? mb_strtolower(trim($claims['email'])) : null;

        $user = User::where('firebase_uid', $uid)->first();
        if ($user) {
            return $user;
        }

        abort_if(! $email, 422, 'Akun Firebase tidak memiliki email.');

        // Akun yang didaftarkan admin (tutor atau siswa) ditautkan lewat email.
        $existing = User::where('email', $email)->first();
        if ($existing) {
            abort_if($existing->firebase_uid !== null, 409, 'Email ini sudah terhubung dengan akun lain.');
            $verifiedOk = ! config('firebase.require_verified_email') || ($claims['email_verified'] ?? false);
            abort_unless($verifiedOk, 403, 'Verifikasi email Anda terlebih dahulu.');

            $existing->update([
                'firebase_uid' => $uid,
                'photo_url' => $existing->photo_url ?? ($claims['picture'] ?? null),
            ]);
            $this->forum->syncUser($existing->load('role'));

            return $existing;
        }

        // Pengguna baru yang mendaftar sendiri otomatis menjadi siswa.
        $user = User::create([
            'role_id' => Role::idOf('siswa'),
            'firebase_uid' => $uid,
            'name' => $claims['name'] ?? Str::before($email, '@'),
            'email' => $email,
            'photo_url' => $claims['picture'] ?? null,
            'is_active' => true,
        ]);

        return $user;
    }
}
