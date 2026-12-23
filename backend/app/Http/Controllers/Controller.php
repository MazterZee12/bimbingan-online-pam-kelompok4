<?php

namespace App\Http\Controllers;

use App\Models\ClassRoom;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

abstract class Controller
{
    protected function ok(mixed $data = null, int $status = 200, ?string $message = null): JsonResponse
    {
        $body = ['data' => $data];
        if ($message !== null) {
            $body['message'] = $message;
        }

        return response()->json($body, $status);
    }

    /** Admin atau tutor pengampu kelas. */
    protected function mustManage(Request $request, ClassRoom $class): User
    {
        $user = $request->user();
        abort_unless($user->managesClass($class), 403, 'Anda tidak mengelola kelas ini.');

        return $user;
    }

    /** Admin, tutor pengampu, atau siswa yang sudah aktif di kelas. */
    protected function mustAccess(Request $request, ClassRoom $class): User
    {
        $user = $request->user();
        abort_unless($user->canAccessClass($class), 403, 'Anda tidak memiliki akses ke kelas ini.');

        return $user;
    }

    /** Ubah input tanggal (ISO 8601 atau Y-m-d H:i:s) ke zona waktu aplikasi sebelum disimpan. */
    protected function toAppTime(string $value): Carbon
    {
        return Carbon::parse($value)->setTimezone(config('app.timezone'));
    }
}
