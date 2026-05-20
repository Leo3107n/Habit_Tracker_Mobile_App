import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Animated check button for marking a habit complete/incomplete.
class HabitCheckButton extends StatelessWidget {
  final bool isCompleted;
  final Color habitColor;
  final VoidCallback onTap;

  const HabitCheckButton({
    super.key,
    required this.isCompleted,
    required this.habitColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isCompleted ? habitColor : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: isCompleted ? habitColor : AppColors.divider,
            width: 2,
          ),
        ),
        child: isCompleted
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
            : null,
      ),
    );
  }
}
