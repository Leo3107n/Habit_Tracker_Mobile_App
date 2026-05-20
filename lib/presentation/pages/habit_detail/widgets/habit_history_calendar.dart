import 'package:flutter/material.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';

/// A compact 7-week history grid showing completed days.
class HabitHistoryCalendar extends StatelessWidget {
  final Set<String> completedDateKeys; // 'yyyy-MM-dd'
  final Color color;

  const HabitHistoryCalendar({
    super.key,
    required this.completedDateKeys,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().dateOnly;
    // Build 7 weeks (49 days) ending today
    final days = List.generate(
      49,
      (i) => today.subtract(Duration(days: 48 - i)),
    );

    final weekDayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Last 7 Weeks', style: AppTextStyles.labelLarge),
        const SizedBox(height: AppDimensions.sm),
        Row(
          children: weekDayLabels
              .map((d) => Expanded(
                    child: Center(
                      child: Text(d, style: AppTextStyles.labelSmall),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: AppDimensions.xs),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemCount: days.length,
          itemBuilder: (context, index) {
            final day = days[index];
            final key = day.dateKey;
            final isCompleted = completedDateKeys.contains(key);
            final isToday = day.isToday;
            final isFuture = day.isAfter(today);

            return Container(
              decoration: BoxDecoration(
                color: isFuture
                    ? Colors.transparent
                    : isCompleted
                        ? color
                        : color.withAlpha(20),
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                border: isToday
                    ? Border.all(color: color, width: 2)
                    : null,
              ),
              child: isCompleted
                  ? Icon(Icons.check_rounded,
                      size: 12, color: Colors.white)
                  : null,
            );
          },
        ),
      ],
    );
  }
}
