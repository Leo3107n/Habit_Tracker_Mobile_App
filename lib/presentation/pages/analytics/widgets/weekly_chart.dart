import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/analytics_data.dart';

class WeeklyChart extends StatelessWidget {
  final List<DailyStats> stats;

  const WeeklyChart({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) {
      return const SizedBox(
        height: 180,
        child: Center(child: Text('No data yet')),
      );
    }

    final maxY = stats
        .map((s) => s.total.toDouble())
        .fold(1.0, (a, b) => a > b ? a : b);

    return SizedBox(
      height: 180,
      child: BarChart(
        BarChartData(
          maxY: maxY + 1,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final s = stats[group.x];
                return BarTooltipItem(
                  '${s.completed}/${s.total}',
                  AppTextStyles.labelSmall
                      .copyWith(color: Colors.white),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= stats.length) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    DateFormat('E').format(stats[index].date),
                    style: AppTextStyles.labelSmall,
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: false),
          barGroups: stats.asMap().entries.map((entry) {
            final i = entry.key;
            final s = entry.value;
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: s.total.toDouble(),
                  color: AppColors.primary.withAlpha(40),
                  width: 18,
                  borderRadius: BorderRadius.circular(4),
                ),
                BarChartRodData(
                  toY: s.completed.toDouble(),
                  color: AppColors.primary,
                  width: 18,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
