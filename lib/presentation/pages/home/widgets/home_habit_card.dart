import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/enums/habit_category.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/habit_entity.dart';
import '../../../providers/completions_provider.dart';
import '../../../widgets/common/app_card.dart';
import 'habit_check_button.dart';

class HomeHabitCard extends ConsumerWidget {
  final HabitEntity habit;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const HomeHabitCard({
    super.key,
    required this.habit,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completionsState = ref.watch(completionsForDateProvider);
    final isCompleted = completionsState.isHabitCompleted(habit.id);
    final category = HabitCategoryX.fromId(habit.categoryId);
    final habitColor = AppColors.fromHex(habit.colorHex);

    return AppCard(
      onTap: onTap ?? () => context.push('/home/habit/${habit.id}'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.md,
        vertical: AppDimensions.sm + 4,
      ),
      child: Row(
        children: [
          // Category icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: habitColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            ),
            child: Icon(
              category.icon,
              color: habitColor,
              size: AppDimensions.iconSizeMd,
            ),
          ),
          const SizedBox(width: AppDimensions.md),

          // Title + category label
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.title,
                  style: AppTextStyles.h4.copyWith(
                    decoration: isCompleted
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    color: isCompleted
                        ? AppColors.textSecondaryLight
                        : null,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  category.label,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: habitColor,
                  ),
                ),
              ],
            ),
          ),

          // Options menu
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded,
                size: 20, color: AppColors.textHintLight),
            onSelected: (value) {
              if (value == 'edit') onEdit?.call();
              if (value == 'delete') onDelete?.call();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(
                value: 'delete',
                child: Text('Delete',
                    style: TextStyle(color: AppColors.error)),
              ),
            ],
          ),

          // Check button
          HabitCheckButton(
            isCompleted: isCompleted,
            habitColor: habitColor,
            onTap: () {
              ref.read(completionsForDateProvider.notifier).toggle(habit.id);
            },
          ),
        ],
      ),
    );
  }
}
