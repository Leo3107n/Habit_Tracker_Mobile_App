import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../widgets/common/animated_counter.dart';

class StatsSummaryRow extends StatelessWidget {
  final int totalCompletions;
  final int currentStreak;
  final int bestStreak;
  final double completionRate;

  const StatsSummaryRow({
    super.key,
    required this.totalCompletions,
    required this.currentStreak,
    required this.bestStreak,
    required this.completionRate,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatCell(
          icon: Icons.check_circle_rounded,
          color: AppColors.primary,
          value: totalCompletions,
          label: 'Total',
        ),
        _StatCell(
          icon: Icons.local_fire_department_rounded,
          color: AppColors.warning,
          value: currentStreak,
          label: 'Streak',
          suffix: 'd',
        ),
        _StatCell(
          icon: Icons.emoji_events_rounded,
          color: AppColors.warning,
          value: bestStreak,
          label: 'Best',
          suffix: 'd',
        ),
        _StatCell(
          icon: Icons.percent_rounded,
          color: AppColors.catLearning,
          value: (completionRate * 100).round(),
          label: 'Rate',
          suffix: '%',
        ),
      ],
    );
  }
}

class _StatCell extends StatelessWidget {
  final IconData icon;
  final Color color;
  final int value;
  final String label;
  final String suffix;

  const _StatCell({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AppDimensions.xs),
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.md,
          horizontal: AppDimensions.sm,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.cardLight,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: AppDimensions.iconSizeMd),
            const SizedBox(height: AppDimensions.xs),
            AnimatedCounter(
              value: value,
              suffix: suffix,
              style: AppTextStyles.h4.copyWith(color: color),
            ),
            Text(label, style: AppTextStyles.labelSmall),
          ],
        ),
      ),
    );
  }
}
