<?php

namespace App\Services;

use App\Models\UserNotification;
use Throwable;

/**
 * Satu pintu notifikasi: simpan ke inbox database (selalu) lalu kirim push FCM (bila dikonfigurasi).
 * Inbox dipakai layar Notifikasi, field data menentukan halaman yang dibuka saat notifikasi diketuk.
 */
class Notifier
{
    public function __construct(private FcmService $fcm)
    {
    }

    /** @param iterable<int> $userIds */
    public function toUsers(iterable $userIds, string $title, string $body, array $data = []): void
    {
        $ids = collect($userIds)->map(fn ($id) => (int) $id)->filter()->unique()->values();
        if ($ids->isEmpty()) {
            return;
        }

        try {
            $now = now();
            $json = $data ? json_encode($data) : null;

            UserNotification::insert($ids->map(fn ($id) => [
                'user_id' => $id,
                'type' => (string) ($data['type'] ?? 'info'),
                'title' => mb_substr($title, 0, 200),
                'body' => mb_substr($body, 0, 500),
                'data' => $json,
                'read_at' => null,
                'created_at' => $now,
                'updated_at' => $now,
            ])->all());
        } catch (Throwable $e) {
            report($e);
        }

        $this->fcm->push($ids, $title, $body, $data);
    }
}
