import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../widgets/charts/circular_progress.dart';
import '../../../widgets/common/animated_counter.dart';

class CompletionRateCard extends StatelessWidget {
  final double rate; // 0.0–1.0
  final int completed;
  final int total;

  const CompletionRateCard({
    super.key,
    required this.rate,
    required this.completed,
    required this.total,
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
          CircularProgressWidget(
            progress: rate,
            size: 90,
            strokeWidth: 9,
            color: AppColors.primary,
            label: '${(rate * 100).round()}%',
            sublabel: 'rate',
          ),
          const SizedBox(width: AppDimensions.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Completion Rate', style: AppTextStyles.h4),
                const SizedBox(height: AppDimensions.xs),
                Row(
                  children: [
                    AnimatedCounter(
                      value: completed,
                      style: AppTextStyles.h3
                          .copyWith(color: AppColors.primary),
                    ),
                    Text(' / $total completions',
                        style: AppTextStyles.bodySmall),
                  ],
                ),
                const SizedBox(height: AppDimensions.xs),
                Text(
                  rate >= 0.8
                      ? '🔥 Excellent consistency!'
                      : rate >= 0.5
                          ? '👍 Good progress'
                          : '💪 Keep going!',
                  style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondaryLight),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
