import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/enums/habit_frequency.dart';
import '../../../core/extensions/date_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/habit_entity.dart';
import '../../providers/auth_provider.dart';
import '../../providers/completions_provider.dart';
import '../../providers/habit_provider.dart';
import '../../widgets/common/app_snackbar.dart';
import 'widgets/daily_progress_header.dart';
import 'widgets/date_selector.dart';
import 'widgets/home_habit_card.dart';

class HomePages extends ConsumerWidget {
  const HomePages({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitState = ref.watch(habitListProvider);
    final completionsState = ref.watch(completionsForDateProvider);
    final selectedDate = ref.watch(selectedDateProvider);

    final completedCount = completionsState.completedHabitIds
        .where((id) => habitState.habits.any((h) => h.id == id))
        .length;
    final totalCount = habitState.habits.where((h) => !h.isArchived).length;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('My Habits 🌿', style: AppTextStyles.h3.copyWith(color: Colors.white)),
            Text(
              selectedDate.isToday
                  ? 'Today'
                  : selectedDate.isYesterday
                      ? 'Yesterday'
                      : selectedDate.shortDisplay,
              style: AppTextStyles.labelMedium.copyWith(color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (!context.mounted) return;
              context.go('/login');
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () => context.push('/create-habit'),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('New Habit',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: habitState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : habitState.error != null && habitState.habits.isEmpty
              ? _ErrorView(
                  message: habitState.error!,
                  onRetry: () => ref.read(habitListProvider.notifier).loadHabits(),
                )
              : RefreshIndicator(
                  onRefresh: () =>
                      ref.read(habitListProvider.notifier).loadHabits(),
                  child: CustomScrollView(
                    slivers: [
                      // Progress header
                      SliverToBoxAdapter(
                        child: DailyProgressHeader(
                          completed: completedCount,
                          total: totalCount,
                        ),
                      ),

                      // Date selector
                      const SliverToBoxAdapter(child: SizedBox(height: AppDimensions.sm)),
                      const SliverToBoxAdapter(child: DateSelector()),
                      const SliverToBoxAdapter(child: SizedBox(height: AppDimensions.md)),

                      // Section label
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppDimensions.pagePaddingH),
                          child: Text(
                            'Habits',
                            style: AppTextStyles.labelLarge.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: AppDimensions.sm)),

                      // Habit list or empty state
                      if (habitState.habits.isEmpty)
                        SliverFillRemaining(
                          child: _EmptyHabitsView(
                            onCreateHabit: () => context.push('/create-habit'),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            AppDimensions.pagePaddingH,
                            0,
                            AppDimensions.pagePaddingH,
                            100, // FAB clearance
                          ),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final habit = habitState.habits[index];
                                return HomeHabitCard(
                                  habit: habit,
                                  onEdit: () =>
                                      _showEditDialog(context, ref, habit),
                                  onDelete: () =>
                                      _confirmDelete(context, ref, habit),
                                );
                              },
                              childCount: habitState.habits.length,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }

  Future<void> _showEditDialog(
      BuildContext context, WidgetRef ref, HabitEntity habit) async {
    final titleController = TextEditingController(text: habit.title);
    HabitFrequency selectedFrequency = habit.frequency;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Edit Habit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Habit name'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<HabitFrequency>(
                initialValue: selectedFrequency,
                decoration: const InputDecoration(labelText: 'Frequency'),
                items: HabitFrequency.values
                    .map((f) => DropdownMenuItem(
                          value: f,
                          child: Text(_freqLabel(f)),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => selectedFrequency = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final success =
                    await ref.read(habitListProvider.notifier).updateHabit(
                          habit: habit,
                          title: titleController.text,
                          frequency: selectedFrequency,
                        );
                if (!dialogContext.mounted) return;
                Navigator.of(dialogContext).pop();
                if (!success && context.mounted) {
                  AppSnackbar.error(context,
                      ref.read(habitListProvider).error ?? 'Update failed');
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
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
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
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
        AppSnackbar.success(context, '"${habit.title}" deleted');
      } else {
        AppSnackbar.error(
            context, ref.read(habitListProvider).error ?? 'Delete failed');
      }
    }
  }

  static String _freqLabel(HabitFrequency f) {
    switch (f) {
      case HabitFrequency.daily:
        return 'Daily';
      case HabitFrequency.weekly:
        return 'Weekly';
      case HabitFrequency.monthly:
        return 'Monthly';
      case HabitFrequency.custom:
        return 'Custom';
    }
  }
}

// ── Private sub-widgets ────────────────────────────────────────────────────

class _EmptyHabitsView extends StatelessWidget {
  final VoidCallback onCreateHabit;

  const _EmptyHabitsView({required this.onCreateHabit});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.track_changes_rounded,
              size: 72,
              color: AppColors.primary.withOpacity(0.4),
            ),
            const SizedBox(height: AppDimensions.md),
            Text(
              'No habits yet',
              style: AppTextStyles.h3,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.sm),
            Text(
              'Start building better routines today 🚀',
              style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondaryLight),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.lg),
            ElevatedButton.icon(
              onPressed: onCreateHabit,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create your first habit'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 56, color: AppColors.error),
            const SizedBox(height: AppDimensions.md),
            Text(message,
                style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: AppDimensions.lg),
            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
