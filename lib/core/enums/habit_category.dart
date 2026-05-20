import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum HabitCategory {
  health,
  fitness,
  mindfulness,
  learning,
  productivity,
  social,
  finance,
  other,
}

extension HabitCategoryX on HabitCategory {
  String get label {
    switch (this) {
      case HabitCategory.health:
        return 'Health';
      case HabitCategory.fitness:
        return 'Fitness';
      case HabitCategory.mindfulness:
        return 'Mindfulness';
      case HabitCategory.learning:
        return 'Learning';
      case HabitCategory.productivity:
        return 'Productivity';
      case HabitCategory.social:
        return 'Social';
      case HabitCategory.finance:
        return 'Finance';
      case HabitCategory.other:
        return 'Other';
    }
  }

  String get id => name; // e.g. 'health', 'fitness'

  Color get color {
    switch (this) {
      case HabitCategory.health:
        return AppColors.catHealth;
      case HabitCategory.fitness:
        return AppColors.catFitness;
      case HabitCategory.mindfulness:
        return AppColors.catMindfulness;
      case HabitCategory.learning:
        return AppColors.catLearning;
      case HabitCategory.productivity:
        return AppColors.catProductivity;
      case HabitCategory.social:
        return AppColors.catSocial;
      case HabitCategory.finance:
        return AppColors.catFinance;
      case HabitCategory.other:
        return AppColors.catOther;
    }
  }

  IconData get icon {
    switch (this) {
      case HabitCategory.health:
        return Icons.favorite_rounded;
      case HabitCategory.fitness:
        return Icons.fitness_center_rounded;
      case HabitCategory.mindfulness:
        return Icons.self_improvement_rounded;
      case HabitCategory.learning:
        return Icons.menu_book_rounded;
      case HabitCategory.productivity:
        return Icons.rocket_launch_rounded;
      case HabitCategory.social:
        return Icons.people_rounded;
      case HabitCategory.finance:
        return Icons.savings_rounded;
      case HabitCategory.other:
        return Icons.category_rounded;
    }
  }

  /// Resolve from a stored [id] string, defaulting to [HabitCategory.other].
  static HabitCategory fromId(String id) {
    return HabitCategory.values.firstWhere(
      (c) => c.id == id,
      orElse: () => HabitCategory.other,
    );
  }
}
