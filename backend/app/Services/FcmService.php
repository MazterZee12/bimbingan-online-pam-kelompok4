<?php

namespace App\Services;

use App\Models\DeviceToken;
use Illuminate\Support\Facades\Http;
use Throwable;

/**
 * F15: kirim push notification lewat FCM HTTP v1.
 * Jika FIREBASE_CREDENTIALS kosong, pemanggilan diabaikan dan tidak pernah melempar error.
 */
class FcmService
{
    public function __construct(private GoogleServiceAccount $google)
    {
    }

    /** @param iterable<int> $userIds */
    public function push(iterable $userIds, string $title, string $body, array $data = []): void
    {
        try {
            $ids = collect($userIds)->unique()->values();
            if ($ids->isEmpty() || ! $this->google->enabled()) {
                return;
            }

            $tokens = DeviceToken::whereIn('user_id', $ids)->pluck('token');
            $access = $tokens->isEmpty() ? null : $this->google->accessToken();
            if (! $access) {
                return;
            }

            $url = "https://fcm.googleapis.com/v1/projects/{$this->google->projectId()}/messages:send";
            $strings = collect($data)->map(fn ($v) => (string) $v)->all();

            foreach ($tokens as $token) {
                $message = ['token' => $token, 'notification' => ['title' => $title, 'body' => $body]];
                if ($strings) {
                    $message['data'] = $strings;
                }

                $res = Http::withToken($access)->timeout(10)->post($url, ['message' => $message]);

                // Token perangkat yang sudah tidak terdaftar dibersihkan
                if ($res->status() === 404 || str_contains($res->body(), 'UNREGISTERED')) {
                    DeviceToken::where('token', $token)->delete();
                }
            }
        } catch (Throwable $e) {
            report($e);
        }
    }
}
