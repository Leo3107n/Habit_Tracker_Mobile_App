import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../providers/analytics_provider.dart';
import '../../widgets/common/shimmer_loading.dart';
import 'widgets/best_streak_card.dart';
import 'widgets/completion_rate_card.dart';
import 'widgets/monthly_chart.dart';
import 'widgets/stats_summary_row.dart';
import 'widgets/weekly_chart.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(analyticsPeriodProvider);
    final analyticsAsync = ref.watch(activeAnalyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
      ),
      body: Column(
        children: [
          // Period toggle
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.pagePaddingH,
              vertical: AppDimensions.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _PeriodTab(
                    label: '7 Days',
                    isSelected: period == AnalyticsPeriod.weekly,
                    onTap: () => ref
                        .read(analyticsPeriodProvider.notifier)
                        .state = AnalyticsPeriod.weekly,
                  ),
                ),
                const SizedBox(width: AppDimensions.sm),
                Expanded(
                  child: _PeriodTab(
                    label: '30 Days',
                    isSelected: period == AnalyticsPeriod.monthly,
                    onTap: () => ref
                        .read(analyticsPeriodProvider.notifier)
                        .state = AnalyticsPeriod.monthly,
                  ),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: analyticsAsync.when(
              loading: () => _LoadingView(),
              error: (e, _) => Center(
                child: Text('Failed to load analytics: $e',
                    style: AppTextStyles.bodyMedium),
              ),
              data: (data) => ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pagePaddingH,
                  vertical: AppDimensions.sm,
                ),
                children: [
                  // Summary row
                  StatsSummaryRow(
                    totalCompletions: data.totalCompletions,
                    currentStreak: data.currentStreak,
                    bestStreak: data.bestStreak,
                    completionRate: data.overallRate,
                  ),
                  const SizedBox(height: AppDimensions.lg),

                  // Streak card
                  BestStreakCard(
                    currentStreak: data.currentStreak,
                    bestStreak: data.bestStreak,
                  ),
                  const SizedBox(height: AppDimensions.md),

                  // Completion rate card
                  CompletionRateCard(
                    rate: data.overallRate,
                    completed: data.totalCompletions,
                    total: data.totalPossible,
                  ),
                  const SizedBox(height: AppDimensions.lg),

                  // Chart
                  Text(
                    period == AnalyticsPeriod.weekly
                        ? 'Daily Completions (7 days)'
                        : 'Completion Rate (30 days)',
                    style: AppTextStyles.h3,
                  ),
                  const SizedBox(height: AppDimensions.sm),
                  Container(
                    padding: const EdgeInsets.all(AppDimensions.md),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.cardDark
                          : AppColors.cardLight,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusXl),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(8),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: period == AnalyticsPeriod.weekly
                        ? WeeklyChart(stats: data.dailyStats)
                        : MonthlyChart(stats: data.dailyStats),
                  ),
                  const SizedBox(height: AppDimensions.xl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PeriodTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.sm + 2),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.primary.withAlpha(15),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTextStyles.labelLarge.copyWith(
            color: isSelected ? Colors.white : AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppDimensions.pagePaddingH),
      children: [
        ShimmerBox(width: double.infinity, height: 80, borderRadius: 16),
        const SizedBox(height: AppDimensions.md),
        ShimmerBox(width: double.infinity, height: 100, borderRadius: 16),
        const SizedBox(height: AppDimensions.md),
        ShimmerBox(width: double.infinity, height: 200, borderRadius: 16),
      ],
    );
  }
}
