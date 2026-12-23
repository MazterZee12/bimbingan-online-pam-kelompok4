<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

// F15: pengingat tenggat tugas setiap pagi
Schedule::command('reminders:deadlines')->dailyAt('08:00')->timezone(config('bimbingan.local_timezone'));
