<?php

return [
    // Database dan server memakai UTC. Zona ini hanya dipakai untuk jadwal pengingat harian.
    'local_timezone' => env('APP_LOCAL_TIMEZONE', 'Asia/Jakarta'),

    // Email akun admin awal yang dibuat oleh seeder.
    'seed_admin_email' => env('SEED_ADMIN_EMAIL', 'admin@bimbel.test'),
];
