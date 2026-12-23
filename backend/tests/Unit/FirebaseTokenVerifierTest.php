<?php

namespace Tests\Unit;

use App\Services\FirebaseTokenVerifier;
use Firebase\JWT\JWT;
use PHPUnit\Framework\TestCase;
use Throwable;

/** Menguji verifikasi Firebase ID Token tanpa jaringan: kunci publik palsu dibuat lokal. */
class FirebaseTokenVerifierTest extends TestCase
{
    private const PROJECT = 'bimbingan-test';

    private string $private;

    private string $public;

    private array $jwks;

    private array $claims;

    protected function setUp(): void
    {
        [$this->private, $this->public, $rsa] = $this->newKey();
        $this->jwks = ['keys' => [[
            'kty' => 'RSA', 'alg' => 'RS256', 'use' => 'sig', 'kid' => 'kid1',
            'n' => $this->b64u($rsa['n']), 'e' => $this->b64u($rsa['e']),
        ]]];

        $now = time();
        $this->claims = [
            'iss' => 'https://securetoken.google.com/'.self::PROJECT, 'aud' => self::PROJECT,
            'sub' => 'uid123', 'user_id' => 'uid123', 'iat' => $now - 10, 'exp' => $now + 3600,
            'email' => 'siswa1@bimbel.test', 'email_verified' => false,
            'firebase' => ['sign_in_provider' => 'password'],
        ];
    }

    public function test_token_valid_diterima(): void
    {
        $claims = FirebaseTokenVerifier::decode($this->token($this->claims), $this->jwks, self::PROJECT);

        $this->assertSame('uid123', $claims['sub']);
        $this->assertSame('siswa1@bimbel.test', $claims['email']);
        $this->assertSame('password', $claims['firebase']['sign_in_provider']);
    }

    public function test_audience_salah_ditolak(): void
    {
        $this->assertRejected(['aud' => 'project-lain'] + $this->claims, 'Audience');
    }

    public function test_issuer_salah_ditolak(): void
    {
        $this->assertRejected(['iss' => 'https://securetoken.google.com/lain'] + $this->claims, 'Issuer');
    }

    public function test_token_kedaluwarsa_ditolak(): void
    {
        $this->assertRejected(['exp' => time() - 3600, 'iat' => time() - 7200] + $this->claims);
    }

    public function test_token_tanpa_subject_ditolak(): void
    {
        $claims = $this->claims;
        unset($claims['sub']);

        $this->assertRejected($claims);
    }

    public function test_tanda_tangan_kunci_lain_ditolak(): void
    {
        [$otherPrivate] = $this->newKey();

        $this->assertRejected($this->claims, null, $otherPrivate);
    }

    public function test_kid_tidak_dikenal_menghasilkan_pesan_kid(): void
    {
        $this->assertRejected($this->claims, 'kid', null, 'kid-asing');
    }

    public function test_serangan_hs256_dengan_kunci_publik_ditolak(): void
    {
        $token = JWT::encode($this->claims, $this->public, 'HS256', 'kid1');

        $this->expectException(Throwable::class);
        FirebaseTokenVerifier::decode($token, $this->jwks, self::PROJECT);
    }

    public function test_alg_none_ditolak(): void
    {
        $token = $this->b64u(json_encode(['alg' => 'none', 'typ' => 'JWT', 'kid' => 'kid1'])).'.'
            .$this->b64u(json_encode($this->claims)).'.';

        $this->expectException(Throwable::class);
        FirebaseTokenVerifier::decode($token, $this->jwks, self::PROJECT);
    }

    public function test_project_id_kosong_ditolak(): void
    {
        $this->expectException(Throwable::class);
        FirebaseTokenVerifier::decode($this->token($this->claims), $this->jwks, '');
    }

    public function test_leeway_global_dikembalikan_setelah_decode(): void
    {
        FirebaseTokenVerifier::decode($this->token($this->claims), $this->jwks, self::PROJECT);

        $this->assertSame(0, JWT::$leeway);
    }

    private function assertRejected(array $claims, ?string $message = null, ?string $key = null, string $kid = 'kid1'): void
    {
        try {
            FirebaseTokenVerifier::decode($this->token($claims, $key, $kid), $this->jwks, self::PROJECT);
        } catch (Throwable $e) {
            if ($message !== null) {
                $this->assertStringContainsString($message, $e->getMessage());
            }
            $this->assertInstanceOf(Throwable::class, $e);

            return;
        }

        $this->fail('Token seharusnya ditolak.');
    }

    private function token(array $claims, ?string $key = null, string $kid = 'kid1'): string
    {
        return JWT::encode($claims, $key ?? $this->private, 'RS256', $kid);
    }

    private function newKey(): array
    {
        $k = openssl_pkey_new(['private_key_bits' => 2048, 'private_key_type' => OPENSSL_KEYTYPE_RSA]);
        openssl_pkey_export($k, $private);
        $details = openssl_pkey_get_details($k);

        return [$private, $details['key'], $details['rsa']];
    }

    private function b64u(string $s): string
    {
        return rtrim(strtr(base64_encode($s), '+/', '-_'), '=');
    }
}
