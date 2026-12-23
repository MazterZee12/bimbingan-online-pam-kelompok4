<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\DeviceToken;
use Illuminate\Http\Request;

// F15: simpan token perangkat FCM
class DeviceTokenController extends Controller
{
    public function store(Request $request)
    {
        $data = $request->validate([
            'token' => 'required|string|max:500',
            'platform' => 'nullable|string|max:20',
        ]);

        // Satu token milik satu pengguna. Bila perangkat berganti akun, token dipindahkan.
        $token = DeviceToken::updateOrCreate(
            ['token' => $data['token']],
            ['user_id' => $request->user()->id, 'platform' => $data['platform'] ?? null]
        );

        return $this->ok($token, 201);
    }

    // Dipanggil saat logout
    public function destroy(Request $request)
    {
        $data = $request->validate(['token' => 'required|string|max:500']);

        DeviceToken::where('token', $data['token'])->where('user_id', $request->user()->id)->delete();

        return $this->ok(null, 200, 'Token dihapus.');
    }
}
