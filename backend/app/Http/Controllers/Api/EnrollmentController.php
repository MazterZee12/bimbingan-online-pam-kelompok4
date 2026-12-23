<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ClassRoom;
use App\Models\Enrollment;
use App\Models\Payment;
use App\Models\Role;
use App\Models\User;
use App\Services\FirestoreSync;
use App\Services\Notifier;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

// F04: pendaftaran dan pembayaran kelas
class EnrollmentController extends Controller
{
    public function __construct(private Notifier $notifier, private FirestoreSync $forum)
    {
    }

    // Daftar pendaftaran milik siswa beserta pembayaran terakhir
    public function index(Request $request)
    {
        $rows = Enrollment::where('user_id', $request->user()->id)
            ->with(['classRoom:id,name,subject,level,fee,schedule', 'latestPayment'])
            ->latest()
            ->get();

        return $this->ok($rows);
    }

    public function show(Request $request, Enrollment $enrollment)
    {
        $user = $request->user();
        $enrollment->load(['classRoom.tutor:id,name', 'payments' => fn ($q) => $q->latest()]);

        abort_unless(
            (int) $enrollment->user_id === (int) $user->id || $user->managesClass($enrollment->classRoom),
            403,
            'Anda tidak memiliki akses.'
        );

        return $this->ok($enrollment);
    }

    // Siswa memilih kelas. Status awal menunggu pembayaran (atau langsung aktif bila kelas gratis).
    public function store(Request $request, ClassRoom $class)
    {
        $user = $request->user();
        abort_unless($class->is_active, 422, 'Kelas tidak aktif.');

        $enrollment = DB::transaction(function () use ($class, $user) {
            // Kunci baris kelas agar kuota tidak terlampaui saat banyak siswa mendaftar bersamaan
            ClassRoom::whereKey($class->id)->lockForUpdate()->first();

            $existing = Enrollment::where('user_id', $user->id)->where('class_id', $class->id)->first();
            abort_if($existing && $existing->status !== 'ditolak', 409, 'Anda sudah terdaftar pada kelas ini.');

            $taken = Enrollment::where('class_id', $class->id)->where('status', '!=', 'ditolak')->count();
            abort_if($taken >= $class->quota, 422, 'Kuota kelas sudah penuh.');

            $status = $class->fee > 0 ? 'menunggu_pembayaran' : 'aktif';

            if ($existing) {
                $existing->update(['status' => $status]);

                return $existing;
            }

            return Enrollment::create(['user_id' => $user->id, 'class_id' => $class->id, 'status' => $status]);
        });

        if ($enrollment->status === 'aktif') {
            $this->forum->addMember($class->id, $user);
        }

        return $this->ok($enrollment->load('classRoom:id,name,fee'), 201);
    }

    // Unggah bukti transfer. Status pendaftaran menjadi menunggu verifikasi.
    public function payment(Request $request, Enrollment $enrollment)
    {
        $user = $request->user();
        abort_unless((int) $enrollment->user_id === (int) $user->id, 403, 'Bukan pendaftaran Anda.');
        abort_unless(
            in_array($enrollment->status, ['menunggu_pembayaran', 'ditolak'], true),
            422,
            'Bukti pembayaran tidak dapat diunggah pada status saat ini.'
        );

        $data = $request->validate([
            'bank_name' => 'required|string|max:100',
            'sender_name' => 'required|string|max:100',
            'amount' => 'nullable|numeric|min:0',
            'proof' => 'required|file|mimes:jpg,jpeg,png,pdf|max:5120',
        ]);

        $class = ClassRoom::findOrFail($enrollment->class_id);

        if ($enrollment->status === 'ditolak') {
            $taken = Enrollment::where('class_id', $class->id)->where('status', '!=', 'ditolak')->count();
            abort_if($taken >= $class->quota, 422, 'Kuota kelas sudah penuh.');
        }

        $path = $request->file('proof')->store("payment-proofs/{$enrollment->id}", 'local');

        $payment = DB::transaction(function () use ($enrollment, $data, $class, $path) {
            $payment = Payment::create([
                'enrollment_id' => $enrollment->id,
                'amount' => $data['amount'] ?? $class->fee,
                'bank_name' => $data['bank_name'],
                'sender_name' => $data['sender_name'],
                'proof_path' => $path,
                'status' => 'menunggu_verifikasi',
            ]);
            $enrollment->update(['status' => 'menunggu_verifikasi']);

            return $payment;
        });

        $adminIds = User::where('role_id', Role::idOf('admin'))->pluck('id');
        $this->notifier->toUsers($adminIds, 'Pembayaran baru', "{$user->name} mengunggah bukti bayar {$class->name}", [
            'type' => 'payment',
            'payment_id' => $payment->id,
        ]);

        return $this->ok($payment, 201, 'Bukti pembayaran terkirim, menunggu verifikasi admin.');
    }
}
