import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/streak_info.dart';
import '../../../widgets/charts/circular_progress.dart';

class HabitStatsCard extends StatelessWidget {
  final StreakInfo streakInfo;
  final Color color;

  const HabitStatsCard({
    super.key,
    required this.streakInfo,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Circular progress
          CircularProgressWidget(
            progress: streakInfo.completionRate30d,
            size: 90,
            strokeWidth: 9,
            color: color,
            label: streakInfo.completionRateLabel,
            sublabel: '30 days',
          ),
          const SizedBox(width: AppDimensions.lg),

          // Stats column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StatRow(
                  icon: Icons.local_fire_department_rounded,
                  color: AppColors.warning,
                  label: 'Current streak',
                  value: '${streakInfo.currentStreak} days',
                ),
                const SizedBox(height: AppDimensions.sm),
                _StatRow(
                  icon: Icons.emoji_events_rounded,
                  color: AppColors.warning,
                  label: 'Best streak',
                  value: '${streakInfo.bestStreak} days',
                ),
                const SizedBox(height: AppDimensions.sm),
                _StatRow(
                  icon: streakInfo.isCompletedToday
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: streakInfo.isCompletedToday
                      ? AppColors.success
                      : AppColors.textHintLight,
                  label: 'Today',
                  value: streakInfo.isCompletedToday ? 'Done ✓' : 'Pending',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _StatRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: AppDimensions.xs),
        Expanded(
          child: Text(label, style: AppTextStyles.bodySmall),
        ),
        Text(value,
            style: AppTextStyles.labelMedium
                .copyWith(color: AppColors.textPrimaryLight)),
      ],
    );
  }
}
