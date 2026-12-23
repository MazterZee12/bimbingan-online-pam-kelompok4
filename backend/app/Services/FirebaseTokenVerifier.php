<?php

namespace App\Services;

use Firebase\JWT\JWK;
use Firebase\JWT\JWT;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use RuntimeException;
use UnexpectedValueException;

/**
 * Verifikasi Firebase ID Token tanpa service account.
 * Token ditandatangani Google (RS256), kunci publiknya diambil dari endpoint JWKS Google.
 */
class FirebaseTokenVerifier
{
    public const JWKS_URL = 'https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com';

    public function isConfigured(): bool
    {
        return filled(config('firebase.project_id'));
    }

    /** Kembalikan claims token (sub, email, name, picture, dan seterusnya) atau lempar exception. */
    public function verify(string $idToken): array
    {
        $projectId = (string) config('firebase.project_id');

        try {
            return self::decode($idToken, $this->keys(false), $projectId);
        } catch (UnexpectedValueException $e) {
            // Google merotasi kunci secara berkala. Ambil ulang bila kid tidak dikenal.
            if (str_contains($e->getMessage(), 'kid')) {
                return self::decode($idToken, $this->keys(true), $projectId);
            }
            throw $e;
        }
    }

    /** Logika murni (tanpa HTTP dan cache) supaya mudah diuji. */
    public static function decode(string $idToken, array $jwks, string $projectId): array
    {
        if ($projectId === '') {
            throw new RuntimeException('FIREBASE_PROJECT_ID belum diisi.');
        }

        $previousLeeway = JWT::$leeway;
        JWT::$leeway = 120;

        try {
            $decoded = JWT::decode($idToken, JWK::parseKeySet($jwks, 'RS256'));
        } finally {
            JWT::$leeway = $previousLeeway;
        }

        $claims = json_decode(json_encode($decoded), true);

        if (($claims['aud'] ?? null) !== $projectId) {
            throw new UnexpectedValueException('Audience token tidak sesuai project.');
        }
        if (($claims['iss'] ?? null) !== 'https://securetoken.google.com/'.$projectId) {
            throw new UnexpectedValueException('Issuer token tidak sesuai project.');
        }
        if (empty($claims['sub']) || ! is_string($claims['sub'])) {
            throw new UnexpectedValueException('Token tidak memiliki subject.');
        }

        return $claims;
    }

    private function keys(bool $refresh): array
    {
        // Batasi pengambilan ulang paksa maksimal sekali per 5 menit.
        if ($refresh && Cache::add('firebase_jwks_refresh_lock', 1, 300)) {
            Cache::forget('firebase_jwks');
        }

        return Cache::remember('firebase_jwks', (int) config('firebase.jwks_ttl', 3600), function () {
            return Http::timeout(10)->acceptJson()->get(self::JWKS_URL)->throw()->json();
        });
    }
}
