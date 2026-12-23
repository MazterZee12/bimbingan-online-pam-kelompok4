<?php

namespace Database\Seeders;

use App\Models\ClassRoom;
use App\Models\Role;
use App\Models\User;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        foreach ([['admin', 'Admin'], ['tutor', 'Tutor'], ['siswa', 'Siswa']] as [$name, $label]) {
            Role::updateOrCreate(['name' => $name], ['label' => $label]);
        }

        // Akun ini hanya "pra daftar". Buat email yang sama di Firebase Authentication,
        // lalu saat login pertama akunnya otomatis tertaut dan role terbaca dari sini.
        $accounts = [
            ['Admin Bimbel', config('bimbingan.seed_admin_email'), 'admin'],
            ['Tutor Matematika', 'tutor1@bimbel.test', 'tutor'],
            ['Tutor Bahasa Inggris', 'tutor2@bimbel.test', 'tutor'],
            ['Siswa Satu', 'siswa1@bimbel.test', 'siswa'],
            ['Siswa Dua', 'siswa2@bimbel.test', 'siswa'],
        ];

        foreach ($accounts as [$name, $email, $role]) {
            User::updateOrCreate(
                ['email' => mb_strtolower($email)],
                ['name' => $name, 'role_id' => Role::idOf($role), 'is_active' => true]
            );
        }

        $classes = [
            ['Matematika SMP Kelas 8', 'Matematika', 'SMP', 'tutor1@bimbel.test', 'Senin dan Rabu 16.00 sampai 17.30', 15, 150000],
            ['Bahasa Inggris Dasar', 'Bahasa Inggris', 'Umum', 'tutor2@bimbel.test', 'Selasa dan Kamis 19.00 sampai 20.30', 20, 120000],
        ];

        foreach ($classes as [$name, $subject, $level, $tutorEmail, $schedule, $quota, $fee]) {
            ClassRoom::updateOrCreate(['name' => $name], [
                'subject' => $subject,
                'level' => $level,
                'tutor_id' => User::where('email', $tutorEmail)->value('id'),
                'schedule' => $schedule,
                'quota' => $quota,
                'fee' => $fee,
                'is_active' => true,
            ]);
        }
    }
}
