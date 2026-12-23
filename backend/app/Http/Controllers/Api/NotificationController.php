<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\UserNotification;
use Illuminate\Http\Request;

// F15: inbox notifikasi dalam aplikasi (daftar, jumlah belum dibaca, tandai dibaca)
class NotificationController extends Controller
{
    // Tambahkan ?unread=1 untuk yang belum dibaca saja, ?limit=50 (maksimal 200)
    public function index(Request $request)
    {
        $userId = $request->user()->id;
        $q = UserNotification::where('user_id', $userId)->latest('id');

        if ($request->boolean('unread')) {
            $q->whereNull('read_at');
        }

        $items = $q->limit(min(max((int) $request->query('limit', 50), 1), 200))->get();

        return response()->json([
            'data' => $items,
            'unread_count' => UserNotification::where('user_id', $userId)->whereNull('read_at')->count(),
        ]);
    }

    public function unreadCount(Request $request)
    {
        $count = UserNotification::where('user_id', $request->user()->id)->whereNull('read_at')->count();

        return $this->ok(['count' => $count]);
    }

    public function read(Request $request, UserNotification $notification)
    {
        abort_unless((int) $notification->user_id === (int) $request->user()->id, 403, 'Bukan notifikasi Anda.');

        if (! $notification->read_at) {
            $notification->update(['read_at' => now()]);
        }

        return $this->ok($notification);
    }

    public function readAll(Request $request)
    {
        $updated = UserNotification::where('user_id', $request->user()->id)
            ->whereNull('read_at')
            ->update(['read_at' => now()]);

        return $this->ok(['updated' => $updated]);
    }
}
