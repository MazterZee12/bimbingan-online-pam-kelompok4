import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:flutter/material.dart';

/// Grafik batang sederhana tanpa paket tambahan (statistik admin, perkembangan nilai).
class BarChartMini extends StatelessWidget {
  const BarChartMini({
    super.key,
    required this.values,
    required this.labels,
    this.maxValue,
    this.height = 110,
    this.color = AppColors.indigo,
  });

  final List<double> values;
  final List<String> labels;
  final double? maxValue;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    var top = maxValue ?? 1.0;
    if (maxValue == null) {
      for (final v in values) {
        if (v > top) top = v;
      }
    }
    return SizedBox(
      height: height + 44,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    values[i] == values[i].roundToDouble() ? values[i].toStringAsFixed(0) : values[i].toStringAsFixed(1),
                    style: AppText.caption,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: (values[i] / top * height).clamp(3.0, height).toDouble(),
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    i < labels.length ? labels[i] : '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
