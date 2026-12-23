<?php

namespace App\Services;

use App\Models\ClassRoom;
use App\Models\User;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Http;
use RuntimeException;
use Throwable;

/**
 * F16 sisi keamanan: menjaga dokumen anggota forum di Firestore (classes/{id}/members/{firebaseUid})
 * agar sama dengan data di MySQL. Aturan Firestore (firestore.rules) hanya mengizinkan baca dan tulis
 * pesan bagi pemilik dokumen anggota tersebut. Semua metode aman dipanggil walau FIREBASE_CREDENTIALS kosong.
 */
class FirestoreSync
{
    public function __construct(private GoogleServiceAccount $google)
    {
    }

    public function addMember(int $classId, User|int $user): void
    {
        $user = $this->resolveUser($user);
        if (! $user) {
            return;
        }

        $this->request('PATCH', $classId, $user, [
            'fields' => [
                'role' => ['stringValue' => (string) $user->roleName()],
                'name' => ['stringValue' => (string) $user->name],
            ],
        ]);
    }

    public function removeMember(int $classId, User|int $user): void
    {
        $user = $this->resolveUser($user);
        if ($user) {
            $this->request('DELETE', $classId, $user);
        }
    }

    /** Samakan keanggotaan satu pengguna dengan MySQL (dipakai saat akun ditautkan atau diaktifkan ulang). */
    public function syncUser(User $user): void
    {
        if (! $user->firebase_uid || ! $this->google->enabled()) {
            return;
        }

        $desired = $user->is_active ? $this->classIdsFor($user) : collect();

        foreach (ClassRoom::pluck('id') as $classId) {
            if ($desired->contains($classId)) {
                $this->addMember((int) $classId, $user);
            } else {
                $this->removeMember((int) $classId, $user);
            }
        }
    }

    public function syncAll(): int
    {
        $count = 0;
        User::with('role')->whereNotNull('firebase_uid')->each(function (User $user) use (&$count) {
            $this->syncUser($user);
            $count++;
        });

        return $count;
    }

    private function classIdsFor(User $user): Collection
    {
        if ($user->isTutor()) {
            return ClassRoom::where('tutor_id', $user->id)->pluck('id');
        }
        if ($user->isSiswa()) {
            return $user->activeClassIds();
        }

        return collect();
    }

    private function resolveUser(User|int $user): ?User
    {
        return $user instanceof User ? $user : User::with('role')->find($user);
    }

    private function request(string $method, int $classId, User $user, ?array $body = null): void
    {
        try {
            if (! $user->firebase_uid || ! $this->google->enabled()) {
                return;
            }
            $token = $this->google->accessToken();
            if (! $token) {
                return;
            }

            $url = "https://firestore.googleapis.com/v1/projects/{$this->google->projectId()}/databases/(default)/documents"
                ."/classes/{$classId}/members/".rawurlencode($user->firebase_uid);

            $http = Http::withToken($token)->timeout(10);
            $res = $method === 'PATCH' ? $http->patch($url, $body) : $http->delete($url);

            if ($res->failed() && $res->status() !== 404) {
                report(new RuntimeException("Sinkronisasi Firestore gagal ({$res->status()}): ".$res->body()));
            }
        } catch (Throwable $e) {
            report($e);
        }
    }
}
