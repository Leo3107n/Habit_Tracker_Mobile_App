import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/streak_info.dart';
import '../../../widgets/common/animated_counter.dart';

class HabitStreakDisplay extends StatelessWidget {
  final StreakInfo streakInfo;
  final Color color;

  const HabitStreakDisplay({
    super.key,
    required this.streakInfo,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StreakTile(
            icon: Icons.local_fire_department_rounded,
            iconColor: AppColors.warning,
            value: streakInfo.currentStreak,
            label: 'Current Streak',
            suffix: ' days',
          ),
        ),
        const SizedBox(width: AppDimensions.md),
        Expanded(
          child: _StreakTile(
            icon: Icons.emoji_events_rounded,
            iconColor: AppColors.warning,
            value: streakInfo.bestStreak,
            label: 'Best Streak',
            suffix: ' days',
          ),
        ),
        const SizedBox(width: AppDimensions.md),
        Expanded(
          child: _StreakTile(
            icon: Icons.percent_rounded,
            iconColor: color,
            value: (streakInfo.completionRate30d * 100).round(),
            label: '30-day Rate',
            suffix: '%',
          ),
        ),
      ],
    );
  }
}

class _StreakTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final int value;
  final String label;
  final String suffix;

  const _StreakTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(AppDimensions.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: AppDimensions.iconSizeMd),
          const SizedBox(height: AppDimensions.xs),
          AnimatedCounter(
            value: value,
            suffix: suffix,
            style: AppTextStyles.h3.copyWith(color: iconColor),
          ),
          const SizedBox(height: 2),
          Text(label,
              style: AppTextStyles.labelSmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
