<?php

namespace App\Http\Middleware;

use App\Models\User;
use App\Services\FirebaseTokenVerifier;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;
use Throwable;

/** Verifikasi Bearer Firebase ID Token di setiap request, lalu pasang user yang sesuai. */
class FirebaseAuth
{
    public function __construct(private FirebaseTokenVerifier $verifier)
    {
    }

    public function handle(Request $request, Closure $next): Response
    {
        if (! $this->verifier->isConfigured()) {
            return response()->json(['message' => 'FIREBASE_PROJECT_ID belum diisi di file .env'], 500);
        }

        $token = $request->bearerToken();
        if (! $token) {
            return response()->json(['message' => 'Token tidak ditemukan.'], 401);
        }

        try {
            $claims = $this->verifier->verify($token);
        } catch (Throwable) {
            return response()->json(['message' => 'Token tidak valid atau kedaluwarsa.'], 401);
        }

        $user = User::with('role')->where('firebase_uid', $claims['sub'])->first();
        if (! $user) {
            return response()->json([
                'message' => 'Pengguna belum terdaftar. Panggil POST /api/auth/login terlebih dahulu.',
                'code' => 'not_registered',
            ], 401);
        }
        if (! $user->is_active) {
            return response()->json(['message' => 'Akun Anda dinonaktifkan.'], 403);
        }

        $request->setUserResolver(fn () => $user);

        return $next($request);
    }
}
