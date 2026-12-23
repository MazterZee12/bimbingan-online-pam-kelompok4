<?php

namespace Tests\Unit;

use App\Services\GradeCalculator;
use PHPUnit\Framework\TestCase;

class GradeCalculatorTest extends TestCase
{
    public function test_tanpa_tugas_semua_nilai_null(): void
    {
        $r = GradeCalculator::summarize([]);

        $this->assertNull($r['average']);
        $this->assertNull($r['final']);
        $this->assertSame(0, $r['total']);
    }

    public function test_belum_ada_nilai_tetap_menghitung_total_tugas(): void
    {
        $r = GradeCalculator::summarize([['score' => null, 'weight' => 10], ['score' => null, 'weight' => 20]]);

        $this->assertNull($r['final']);
        $this->assertSame(0, $r['graded']);
        $this->assertSame(2, $r['total']);
    }

    public function test_nilai_akhir_berbobot_hanya_dari_tugas_yang_dinilai(): void
    {
        $r = GradeCalculator::summarize([
            ['score' => 80, 'weight' => 20],
            ['score' => 90, 'weight' => 30],
            ['score' => null, 'weight' => 50],
        ]);

        $this->assertSame(86.0, $r['final']);
        $this->assertSame(85.0, $r['average']);
        $this->assertSame(2, $r['graded']);
        $this->assertSame(3, $r['total']);
    }

    public function test_pembulatan_dua_desimal(): void
    {
        $r = GradeCalculator::summarize([
            ['score' => 70, 'weight' => 1],
            ['score' => 85, 'weight' => 1],
            ['score' => 90, 'weight' => 1],
        ]);

        $this->assertSame(81.67, $r['average']);
        $this->assertSame(81.67, $r['final']);
    }

    public function test_bobot_nol_memakai_rata_rata_biasa(): void
    {
        $r = GradeCalculator::summarize([['score' => 60, 'weight' => 0], ['score' => 100, 'weight' => 0]]);

        $this->assertSame(80.0, $r['final']);
    }

    public function test_nilai_nol_tetap_dihitung_sebagai_nilai(): void
    {
        $r = GradeCalculator::summarize([['score' => 100, 'weight' => 70], ['score' => 0, 'weight' => 30]]);

        $this->assertSame(70.0, $r['final']);
        $this->assertSame(2, $r['graded']);
    }
}
