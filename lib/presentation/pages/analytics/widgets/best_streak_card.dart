import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../widgets/common/animated_counter.dart';

class BestStreakCard extends StatelessWidget {
  final int currentStreak;
  final int bestStreak;

  const BestStreakCard({
    super.key,
    required this.currentStreak,
    required this.bestStreak,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.warning.withAlpha(200),
            AppColors.warning.withAlpha(120),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_fire_department_rounded,
              size: 48, color: Colors.white),
          const SizedBox(width: AppDimensions.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Streak',
                    style: AppTextStyles.labelLarge
                        .copyWith(color: Colors.white70)),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    AnimatedCounter(
                      value: currentStreak,
                      style: AppTextStyles.h1
                          .copyWith(color: Colors.white),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(
                          bottom: AppDimensions.xs, left: 4),
                      child: Text('days',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: Colors.white70)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Best',
                  style: AppTextStyles.labelSmall
                      .copyWith(color: Colors.white70)),
              Text('$bestStreak days',
                  style: AppTextStyles.labelLarge
                      .copyWith(color: Colors.white)),
            ],
          ),
        ],
      ),
    );
  }
}
