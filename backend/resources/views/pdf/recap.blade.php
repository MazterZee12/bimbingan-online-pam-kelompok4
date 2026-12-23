<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <title>Rekap Nilai</title>
    <style>
        body { font-family: DejaVu Sans, sans-serif; font-size: 10px; color: #222; }
        h2 { margin: 0 0 4px 0; }
        p { margin: 0 0 10px 0; }
        table { border-collapse: collapse; width: 100%; }
        th, td { border: 1px solid #555; padding: 4px 5px; text-align: left; }
        th { background: #eeeeee; }
        .num { text-align: center; }
    </style>
</head>
<body>
    <h2>Rekap Nilai</h2>
    <p>
        Kelas: {{ $data['class']['name'] }} ({{ $data['class']['subject'] }})<br>
        Dicetak: {{ now()->format('d/m/Y H:i') }}
    </p>

    <table>
        <thead>
            <tr>
                <th>Nama</th>
                @foreach ($data['assignments'] as $a)
                    <th class="num">{{ $a->title }}<br>bobot {{ rtrim(rtrim(number_format($a->weight, 2, '.', ''), '0'), '.') }}</th>
                @endforeach
                <th class="num">Rata rata</th>
                <th class="num">Nilai akhir</th>
            </tr>
        </thead>
        <tbody>
            @forelse ($data['students'] as $row)
                <tr>
                    <td>{{ $row['student']['name'] }}</td>
                    @foreach ($row['items'] as $item)
                        <td class="num">
                            @if ($item['score'] !== null)
                                {{ $item['score'] }}{{ $item['is_late'] ? ' (terlambat)' : '' }}
                            @elseif ($item['submitted'])
                                belum dinilai
                            @else
                                belum kumpul
                            @endif
                        </td>
                    @endforeach
                    <td class="num">{{ $row['summary']['average'] ?? 'belum ada' }}</td>
                    <td class="num">{{ $row['summary']['final'] ?? 'belum ada' }}</td>
                </tr>
            @empty
                <tr><td colspan="{{ count($data['assignments']) + 3 }}">Belum ada peserta aktif.</td></tr>
            @endforelse
        </tbody>
    </table>
</body>
</html>
