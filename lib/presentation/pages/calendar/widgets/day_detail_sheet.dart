import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/enums/habit_category.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/completion_entity.dart';
import '../../../../domain/entities/habit_entity.dart';
import '../../../providers/calendar_provider.dart';
import '../../../providers/habit_provider.dart';

class DayDetailSheet extends ConsumerWidget {
  final DateTime date;

  const DayDetailSheet({super.key, required this.date});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completionsAsync = ref.watch(selectedDayCompletionsProvider);
    final habitState = ref.watch(habitListProvider);
    final allHabits = habitState.habits.where((h) => !h.isArchived).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.35,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppDimensions.radiusXl),
            ),
          ),
          child: Column(
            children: [
              // ── Drag handle ──────────────────────────────────────────
              Container(
                margin: const EdgeInsets.only(top: AppDimensions.sm),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // ── Header ───────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.md,
                  AppDimensions.sm,
                  AppDimensions.xs,
                  AppDimensions.sm,
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(date.mediumDisplay, style: AppTextStyles.h3),
                        Text(
                          date.isToday ? 'Today' : date.dayName,
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // ── Body ─────────────────────────────────────────────────
              Expanded(
                child: completionsAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.primary),
                  ),
                  error: (_, __) => const Center(
                    child: Text('Failed to load completions'),
                  ),
                  data: (completions) {
                    // Build a set of completed habit IDs for O(1) lookup
                    final completedIds = {
                      for (final c in completions) c.habitId: c
                    };

                    if (allHabits.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.track_changes_rounded,
                                size: 48,
                                color: AppColors.textHintLight),
                            const SizedBox(height: AppDimensions.sm),
                            Text(
                              'No habits created yet',
                              style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondaryLight),
                            ),
                          ],
                        ),
                      );
                    }

                    // Summary row
                    final completedCount = completedIds.length;
                    final totalCount = allHabits.length;

                    return Column(
                      children: [
                        // ── Summary chip ──────────────────────────────
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.md,
                            vertical: AppDimensions.sm,
                          ),
                          child: Row(
                            children: [
                              _SummaryChip(
                                icon: Icons.check_circle_rounded,
                                color: AppColors.success,
                                label: '$completedCount completed',
                              ),
                              const SizedBox(width: AppDimensions.sm),
                              _SummaryChip(
                                icon: Icons.cancel_rounded,
                                color: AppColors.error,
                                label:
                                    '${totalCount - completedCount} missed',
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 1),

                        // ── Habit list ────────────────────────────────
                        Expanded(
                          child: ListView.separated(
                            controller: scrollController,
                            padding: const EdgeInsets.symmetric(
                              vertical: AppDimensions.sm,
                            ),
                            itemCount: allHabits.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1, indent: 72),
                            itemBuilder: (context, index) {
                              final habit = allHabits[index];
                              final completion =
                                  completedIds[habit.id];
                              return _HabitStatusTile(
                                habit: habit,
                                completion: completion,
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Summary chip ─────────────────────────────────────────────────────────────

class _SummaryChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _SummaryChip({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.sm + 2,
        vertical: AppDimensions.xs,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(AppDimensions.radiusCircle),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

// ── Individual habit row ──────────────────────────────────────────────────────

class _HabitStatusTile extends StatelessWidget {
  final HabitEntity habit;
  final CompletionEntity? completion; // null = not completed

  const _HabitStatusTile({
    required this.habit,
    required this.completion,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = completion != null;
    final category = HabitCategoryX.fromId(habit.categoryId);
    final habitColor = AppColors.fromHex(habit.colorHex);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.md,
        vertical: AppDimensions.xs,
      ),

      // Category icon on the left
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: habitColor.withAlpha(25),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        ),
        child: Icon(category.icon, color: habitColor, size: 22),
      ),

      // Habit name + category label
      title: Text(
        habit.title,
        style: AppTextStyles.labelLarge.copyWith(
          decoration: isCompleted
              ? TextDecoration.lineThrough
              : TextDecoration.none,
          color: isCompleted
              ? AppColors.textSecondaryLight
              : null,
        ),
      ),
      subtitle: Text(
        isCompleted
            ? 'Done at ${_timeLabel(completion!.completedAt)}'
            : category.label,
        style: AppTextStyles.bodySmall.copyWith(
          color: isCompleted ? AppColors.success : null,
        ),
      ),

      // Status icon on the right
      trailing: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isCompleted
              ? AppColors.success.withAlpha(20)
              : AppColors.error.withAlpha(20),
          shape: BoxShape.circle,
        ),
        child: Icon(
          isCompleted
              ? Icons.check_rounded
              : Icons.close_rounded,
          color: isCompleted ? AppColors.success : AppColors.error,
          size: 20,
        ),
      ),
    );
  }

  String _timeLabel(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}
