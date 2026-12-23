<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\AccountLinker;
use App\Services\FirebaseTokenVerifier;
use Illuminate\Http\Request;
use Throwable;

class AuthController extends Controller
{
    // F01: tukar Firebase ID Token (email password atau Google Sign In) menjadi data user dan role
    public function login(Request $request, FirebaseTokenVerifier $verifier, AccountLinker $linker)
    {
        if (! $verifier->isConfigured()) {
            return response()->json(['message' => 'FIREBASE_PROJECT_ID belum diisi di file .env'], 500);
        }

        $token = $request->input('id_token') ?: $request->bearerToken();
        if (! $token) {
            return response()->json(['message' => 'id_token wajib dikirim.'], 422);
        }

        try {
            $claims = $verifier->verify($token);
        } catch (Throwable) {
            return response()->json(['message' => 'Token Firebase tidak valid atau kedaluwarsa.'], 401);
        }

        $user = $linker->resolve($claims);
        abort_unless($user->is_active, 403, 'Akun Anda dinonaktifkan.');

        return $this->ok($user->load('role'));
    }

    // F01: data pengguna yang sedang login
    public function me(Request $request)
    {
        return $this->ok($request->user());
    }

    // Bonus: ubah profil sendiri
    public function updateMe(Request $request)
    {
        $data = $request->validate([
            'name' => 'sometimes|required|string|max:100',
            'phone' => 'nullable|string|max:30',
        ]);

        $request->user()->update($data);

        return $this->ok($request->user()->fresh('role'));
    }
}
