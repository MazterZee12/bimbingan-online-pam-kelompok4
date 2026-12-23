<?php

use App\Http\Controllers\Api\AnnouncementController;
use App\Http\Controllers\Api\AssignmentController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ClassController;
use App\Http\Controllers\Api\DashboardController;
use App\Http\Controllers\Api\DeviceTokenController;
use App\Http\Controllers\Api\EnrollmentController;
use App\Http\Controllers\Api\GradeController;
use App\Http\Controllers\Api\MaterialController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\PaymentController;
use App\Http\Controllers\Api\RecapController;
use App\Http\Controllers\Api\SessionController;
use App\Http\Controllers\Api\SubmissionController;
use App\Http\Controllers\Api\UserController;
use Illuminate\Support\Facades\Route;

// Semua path memakai prefix /api (diatur di bootstrap/app.php).

// F01: satu satunya endpoint tanpa token
Route::post('/auth/login', [AuthController::class, 'login'])->middleware('throttle:30,1');

Route::middleware('firebase')->group(function () {

    // F01 dan bonus
    Route::get('/me', [AuthController::class, 'me']);
    Route::put('/me', [AuthController::class, 'updateMe']);
    Route::get('/dashboard', [DashboardController::class, 'index']);

    // F15: inbox notifikasi dan token perangkat
    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::get('/notifications/unread-count', [NotificationController::class, 'unreadCount']);
    Route::post('/notifications/read-all', [NotificationController::class, 'readAll']);
    Route::post('/notifications/{notification}/read', [NotificationController::class, 'read']);
    Route::post('/device-tokens', [DeviceTokenController::class, 'store']);
    Route::delete('/device-tokens', [DeviceTokenController::class, 'destroy']);

    // Endpoint baca yang dipakai banyak role (hak akses diperiksa di controller)
    Route::get('/classes', [ClassController::class, 'index']);
    Route::get('/classes/{class}', [ClassController::class, 'show']);
    Route::get('/classes/{class}/materials', [MaterialController::class, 'index']);
    Route::get('/materials/{material}', [MaterialController::class, 'show']);
    Route::get('/materials/{material}/download', [MaterialController::class, 'download']);
    Route::get('/classes/{class}/assignments', [AssignmentController::class, 'index']);
    Route::get('/assignments/{assignment}', [AssignmentController::class, 'show']);
    Route::get('/assignments/{assignment}/attachment', [AssignmentController::class, 'attachment']);
    Route::get('/submissions/{submission}/file', [SubmissionController::class, 'file']);
    Route::get('/enrollments/{enrollment}', [EnrollmentController::class, 'show']);
    Route::get('/payments/{payment}/proof', [PaymentController::class, 'proof']);
    Route::get('/announcements', [AnnouncementController::class, 'index']);
    Route::get('/announcements/{announcement}', [AnnouncementController::class, 'show']);
    Route::get('/classes/{class}/recap', [RecapController::class, 'show']);
    Route::get('/classes/{class}/recap/pdf', [RecapController::class, 'pdf']);
    Route::get('/sessions', [SessionController::class, 'index']);
    Route::get('/classes/{class}/sessions', [SessionController::class, 'byClass']);

    // Khusus admin
    Route::middleware('role:admin')->group(function () {
        // F02
        Route::get('/admin/users', [UserController::class, 'index']);
        Route::post('/admin/users', [UserController::class, 'store']);
        Route::get('/admin/users/{user}', [UserController::class, 'show']);
        Route::put('/admin/users/{user}', [UserController::class, 'update']);
        Route::patch('/admin/users/{user}/active', [UserController::class, 'setActive']);

        // F03
        Route::post('/admin/classes', [ClassController::class, 'store']);
        Route::put('/admin/classes/{class}', [ClassController::class, 'update']);
        Route::delete('/admin/classes/{class}', [ClassController::class, 'destroy']);

        // F05
        Route::get('/admin/payments', [PaymentController::class, 'index']);
        Route::get('/admin/payments/{payment}', [PaymentController::class, 'show']);
        Route::post('/admin/payments/{payment}/approve', [PaymentController::class, 'approve']);
        Route::post('/admin/payments/{payment}/reject', [PaymentController::class, 'reject']);
    });

    // Admin dan tutor (tutor hanya pada kelas yang diampu, diperiksa di controller)
    Route::middleware('role:admin,tutor')->group(function () {
        Route::get('/classes/{class}/students', [ClassController::class, 'students']);

        // F06
        Route::post('/classes/{class}/materials', [MaterialController::class, 'store']);
        Route::match(['put', 'post'], '/materials/{material}', [MaterialController::class, 'update']);
        Route::delete('/materials/{material}', [MaterialController::class, 'destroy']);

        // F08
        Route::post('/classes/{class}/assignments', [AssignmentController::class, 'store']);
        Route::match(['put', 'post'], '/assignments/{assignment}', [AssignmentController::class, 'update']);
        Route::delete('/assignments/{assignment}', [AssignmentController::class, 'destroy']);

        // F10
        Route::get('/assignments/{assignment}/submissions', [SubmissionController::class, 'index']);
        Route::put('/submissions/{submission}/grade', [GradeController::class, 'upsert']);

        // F11
        Route::post('/announcements', [AnnouncementController::class, 'store']);
        Route::put('/announcements/{announcement}', [AnnouncementController::class, 'update']);
        Route::delete('/announcements/{announcement}', [AnnouncementController::class, 'destroy']);

        // F14
        Route::post('/classes/{class}/sessions', [SessionController::class, 'store']);
        Route::put('/sessions/{tutoringSession}', [SessionController::class, 'update']);
        Route::delete('/sessions/{tutoringSession}', [SessionController::class, 'destroy']);
    });

    // Khusus siswa
    Route::middleware('role:siswa')->group(function () {
        // F04
        Route::post('/classes/{class}/enroll', [EnrollmentController::class, 'store']);
        Route::get('/enrollments', [EnrollmentController::class, 'index']);
        Route::post('/enrollments/{enrollment}/payment', [EnrollmentController::class, 'payment']);
        Route::get('/payments', [PaymentController::class, 'mine']);

        // F09
        Route::post('/assignments/{assignment}/submissions', [SubmissionController::class, 'store']);
        Route::get('/assignments/{assignment}/submissions/me', [SubmissionController::class, 'mine']);

        // F13
        Route::get('/recap', [RecapController::class, 'index']);
    });
});
