<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Payment;
use App\Services\FirestoreSync;
use App\Services\Notifier;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

// F05: verifikasi pembayaran (admin)
class PaymentController extends Controller
{
    public function __construct(private Notifier $notifier, private FirestoreSync $forum)
    {
    }

    public function index(Request $request)
    {
        $q = Payment::with(['enrollment.user:id,name,email', 'enrollment.classRoom:id,name,fee']);

        if ($request->filled('status')) {
            $q->where('status', $request->query('status'));
        }

        return $this->ok($q->latest()->get());
    }

    // Detail pembayaran (admin)
    public function show(Payment $payment)
    {
        return $this->ok($payment->load([
            'enrollment.user:id,name,email,phone',
            'enrollment.classRoom:id,name,fee',
            'verifier:id,name',
        ]));
    }

    // Riwayat pembayaran milik siswa yang sedang login
    public function mine(Request $request)
    {
        $payments = Payment::whereHas('enrollment', fn ($q) => $q->where('user_id', $request->user()->id))
            ->with('enrollment.classRoom:id,name,fee')
            ->latest()
            ->get();

        return $this->ok($payments);
    }

    public function approve(Request $request, Payment $payment)
    {
        return $this->resolve($request, $payment, true);
    }

    public function reject(Request $request, Payment $payment)
    {
        return $this->resolve($request, $payment, false);
    }

    // Admin atau pemilik pembayaran dapat melihat bukti transfer
    public function proof(Request $request, Payment $payment)
    {
        $user = $request->user();
        abort_unless(
            $user->isAdmin() || (int) $payment->enrollment->user_id === (int) $user->id,
            403,
            'Anda tidak memiliki akses.'
        );
        abort_unless(Storage::disk('local')->exists($payment->proof_path), 404, 'File tidak ditemukan.');

        return response()->file(Storage::disk('local')->path($payment->proof_path));
    }

    private function resolve(Request $request, Payment $payment, bool $approve)
    {
        abort_unless($payment->status === 'menunggu_verifikasi', 409, 'Pembayaran ini sudah diproses.');

        $data = $request->validate([
            'note' => [$approve ? 'nullable' : 'required', 'string', 'max:500'],
        ]);

        DB::transaction(function () use ($payment, $approve, $data, $request) {
            $payment->update([
                'status' => $approve ? 'disetujui' : 'ditolak',
                'note' => $data['note'] ?? null,
                'verified_by' => $request->user()->id,
                'verified_at' => now(),
            ]);
            $payment->enrollment->update(['status' => $approve ? 'aktif' : 'ditolak']);
        });

        $enrollment = $payment->enrollment()->with(['classRoom:id,name', 'user'])->first();
        $this->notifier->toUsers(
            [$enrollment->user_id],
            $approve ? 'Pembayaran disetujui' : 'Pembayaran ditolak',
            $approve
                ? "Anda sudah dapat mengakses kelas {$enrollment->classRoom->name}"
                : 'Alasan: '.($data['note'] ?? '-'),
            ['type' => 'payment_result', 'enrollment_id' => $enrollment->id]
        );

        if ($approve) {
            $this->forum->addMember($enrollment->class_id, $enrollment->user);
        }

        return $this->ok(
            $payment->fresh(['enrollment.user:id,name,email', 'enrollment.classRoom:id,name']),
            200,
            $approve ? 'Pembayaran disetujui.' : 'Pembayaran ditolak.'
        );
    }
}
