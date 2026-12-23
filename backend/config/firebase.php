<?php

return [
    // ID project Firebase, contoh: bimbingan-online-1a2b3
    'project_id' => env('FIREBASE_PROJECT_ID'),

    // Path file service account JSON. Hanya dibutuhkan untuk F15 (notifikasi FCM).
    'credentials' => env('FIREBASE_CREDENTIALS'),

    // Jika true, akun yang sudah didaftarkan admin hanya ditautkan bila email Firebase sudah terverifikasi.
    // Biarkan false selama demo kuliah, ubah ke true untuk penggunaan sungguhan.
    'require_verified_email' => (bool) env('FIREBASE_REQUIRE_VERIFIED_EMAIL', false),

    // Lama cache kunci publik Google (detik).
    'jwks_ttl' => 3600,
];
