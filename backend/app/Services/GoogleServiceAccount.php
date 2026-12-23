<?php

namespace App\Services;

use Firebase\JWT\JWT;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;

/** Akses Google API (FCM dan Firestore) memakai service account dari FIREBASE_CREDENTIALS. */
class GoogleServiceAccount
{
    private const TOKEN_URI = 'https://oauth2.googleapis.com/token';

    private const SCOPES = 'https://www.googleapis.com/auth/firebase.messaging https://www.googleapis.com/auth/datastore';

    private ?array $account = null;

    private bool $loaded = false;

    public function enabled(): bool
    {
        return $this->account() !== null;
    }

    public function projectId(): ?string
    {
        return $this->account()['project_id'] ?? null;
    }

    public function accessToken(): ?string
    {
        $account = $this->account();
        if (! $account) {
            return null;
        }

        return Cache::remember('google_sa_access_token', 3000, function () use ($account) {
            $now = time();
            $uri = $account['token_uri'] ?? self::TOKEN_URI;

            $assertion = JWT::encode([
                'iss' => $account['client_email'],
                'scope' => self::SCOPES,
                'aud' => $uri,
                'iat' => $now,
                'exp' => $now + 3600,
            ], $account['private_key'], 'RS256');

            return Http::asForm()->timeout(10)->post($uri, [
                'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
                'assertion' => $assertion,
            ])->throw()->json('access_token');
        });
    }

    private function account(): ?array
    {
        if ($this->loaded) {
            return $this->account;
        }
        $this->loaded = true;

        $path = config('firebase.credentials');
        if (! $path) {
            return null;
        }
        if (! is_file($path)) {
            $path = base_path($path);
        }
        if (! is_file($path)) {
            return null;
        }

        $json = json_decode((string) file_get_contents($path), true);
        $ok = is_array($json) && ! empty($json['private_key']) && ! empty($json['client_email']) && ! empty($json['project_id']);

        return $this->account = $ok ? $json : null;
    }
}
