<?php

namespace App\Services;

/** Hitung rata rata dan nilai akhir berbobot (F13). Logika murni tanpa database. */
class GradeCalculator
{
    /**
     * @param  array<int, array{score: float|int|null, weight: float|int}>  $items
     * @return array{average: float|null, final: float|null, graded: int, total: int}
     */
    public static function summarize(array $items): array
    {
        $graded = array_values(array_filter($items, fn ($i) => $i['score'] !== null));
        $total = count($items);

        if (! $graded) {
            return ['average' => null, 'final' => null, 'graded' => 0, 'total' => $total];
        }

        $scores = array_column($graded, 'score');
        $average = array_sum($scores) / count($graded);

        $weightSum = array_sum(array_column($graded, 'weight'));
        $weighted = 0.0;
        foreach ($graded as $i) {
            $weighted += $i['score'] * $i['weight'];
        }
        $final = $weightSum > 0 ? $weighted / $weightSum : $average;

        return [
            'average' => round($average, 2),
            'final' => round($final, 2),
            'graded' => count($graded),
            'total' => $total,
        ];
    }
}
