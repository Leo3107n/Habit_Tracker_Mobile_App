import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/enums/habit_category.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/habit_entity.dart';
import '../../providers/completions_provider.dart';
import '../../providers/habit_provider.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/shimmer_loading.dart';
import 'widgets/habit_history_calendar.dart';
import 'widgets/habit_stats_card.dart';
import 'widgets/habit_streak_display.dart';

class HabitDetailScreen extends ConsumerWidget {
  final String habitId;

  const HabitDetailScreen({super.key, required this.habitId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitState = ref.watch(habitListProvider);
    final habit = habitState.habits.where((h) => h.id == habitId).firstOrNull;

    if (habit == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Habit Detail')),
        body: const Center(child: Text('Habit not found')),
      );
    }

    final color = AppColors.fromHex(habit.colorHex);
    final category = HabitCategoryX.fromId(habit.categoryId);
    final streakAsync = ref.watch(streakInfoProvider(habitId));
    final completionsState = ref.watch(completionsForDateProvider);
    final isCompletedToday = completionsState.isHabitCompleted(habitId);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Coloured app bar ──────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: color,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded,
                    color: Colors.white),
                onPressed: () => _confirmDelete(context, ref, habit),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withAlpha(180)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimensions.pagePaddingH,
                      AppDimensions.xl,
                      AppDimensions.pagePaddingH,
                      AppDimensions.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Icon(category.icon,
                                color: Colors.white70, size: 20),
                            const SizedBox(width: AppDimensions.xs),
                            Text(
                              category.label,
                              style: AppTextStyles.labelMedium
                                  .copyWith(color: Colors.white70),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.xs),
                        Text(
                          habit.title,
                          style: AppTextStyles.h2
                              .copyWith(color: Colors.white),
                        ),
                        if (habit.description.isNotEmpty)
                          Text(
                            habit.description,
                            style: AppTextStyles.bodySmall
                                .copyWith(color: Colors.white70),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Body ──────────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(AppDimensions.pagePaddingH),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Complete today button
                _CompleteTodayButton(
                  isCompleted: isCompletedToday,
                  color: color,
                  onTap: () => ref
                      .read(completionsForDateProvider.notifier)
                      .toggle(habitId),
                ),
                const SizedBox(height: AppDimensions.lg),

                // Stats card
                Text('Statistics', style: AppTextStyles.h3),
                const SizedBox(height: AppDimensions.sm),
                streakAsync.when(
                  loading: () => ShimmerBox(
                      width: double.infinity, height: 110, borderRadius: 16),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (info) => HabitStatsCard(
                    streakInfo: info,
                    color: color,
                  ),
                ),
                const SizedBox(height: AppDimensions.lg),

                // Streak display
                streakAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (info) => HabitStreakDisplay(
                    streakInfo: info,
                    color: color,
                  ),
                ),
                const SizedBox(height: AppDimensions.lg),

                // History calendar
                Text('History', style: AppTextStyles.h3),
                const SizedBox(height: AppDimensions.sm),
                _HistoryCalendarSection(habitId: habitId, color: color),
                const SizedBox(height: AppDimensions.xl),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, HabitEntity habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Habit'),
        content: Text('Delete "${habit.title}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style:
                ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success =
          await ref.read(habitListProvider.notifier).deleteHabit(habit.id);
      if (!context.mounted) return;
      if (success) {
        context.pop();
      } else {
        AppSnackbar.error(context, 'Failed to delete habit');
      }
    }
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────

class _CompleteTodayButton extends StatelessWidget {
  final bool isCompleted;
  final Color color;
  final VoidCallback onTap;

  const _CompleteTodayButton({
    required this.isCompleted,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.md),
        decoration: BoxDecoration(
          color: isCompleted ? color : color.withAlpha(20),
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          border: Border.all(color: color, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isCompleted
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: isCompleted ? Colors.white : color,
            ),
            const SizedBox(width: AppDimensions.sm),
            Text(
              isCompleted ? 'Completed Today ✓' : 'Mark as Complete',
              style: AppTextStyles.labelLarge.copyWith(
                color: isCompleted ? Colors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryCalendarSection extends ConsumerWidget {
  final String habitId;
  final Color color;

  const _HistoryCalendarSection(
      {required this.habitId, required this.color});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(completionRepositoryProvider);

    return FutureBuilder(
      future: repo.getCompletionsForHabit(habitId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return ShimmerBox(
              width: double.infinity, height: 160, borderRadius: 12);
        }
        final completions = snapshot.data!.fold(
          (_) => <String>{},
          (list) => list.map((c) => c.dateKey).toSet(),
        );
        return HabitHistoryCalendar(
          completedDateKeys: completions,
          color: color,
        );
      },
    );
  }
}
