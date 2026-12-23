<?php

namespace App\Console\Commands;

use App\Services\FirestoreSync;
use App\Services\GoogleServiceAccount;
use Illuminate\Console\Command;

// F16: sinkronkan seluruh anggota forum ke Firestore (jalankan sekali setelah setup atau bila data berubah manual)
class SyncForumMembers extends Command
{
    protected $signature = 'firestore:sync-members';

    protected $description = 'Sinkronkan anggota forum kelas (tutor dan siswa aktif) ke Cloud Firestore';

    public function handle(FirestoreSync $sync, GoogleServiceAccount $google): int
    {
        if (! $google->enabled()) {
            $this->error('FIREBASE_CREDENTIALS belum diisi atau file service account tidak ditemukan.');

            return self::FAILURE;
        }

        $count = $sync->syncAll();
        $this->info("Anggota forum disinkronkan untuk {$count} pengguna yang sudah login.");

        return self::SUCCESS;
    }
}
