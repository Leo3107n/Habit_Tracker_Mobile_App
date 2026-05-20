import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Monthly calendar grid with heatmap colouring based on completion count.
class CalendarHeatmap extends StatelessWidget {
  final DateTime month; // first day of the month
  final Map<String, int> heatmap; // 'yyyy-MM-dd' → count
  final DateTime? selectedDay;
  final ValueChanged<DateTime> onDayTap;
  final int maxCount; // used to normalise colour intensity

  const CalendarHeatmap({
    super.key,
    required this.month,
    required this.heatmap,
    required this.onDayTap,
    this.selectedDay,
    this.maxCount = 5,
  });

  @override
  Widget build(BuildContext context) {
    final daysInMonth =
        DateUtils.getDaysInMonth(month.year, month.month);
    final firstWeekday = DateTime(month.year, month.month, 1).weekday; // 1=Mon
    final leadingBlanks = firstWeekday - 1;

    final dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Month header
        Text(
          DateFormat('MMMM yyyy').format(month),
          style: AppTextStyles.h3,
        ),
        const SizedBox(height: AppDimensions.sm),

        // Day-of-week labels
        Row(
          children: dayLabels
              .map((d) => Expanded(
                    child: Center(
                      child: Text(d, style: AppTextStyles.labelSmall),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: AppDimensions.xs),

        // Grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemCount: leadingBlanks + daysInMonth,
          itemBuilder: (context, index) {
            if (index < leadingBlanks) return const SizedBox.shrink();

            final day = index - leadingBlanks + 1;
            final date = DateTime(month.year, month.month, day);
            final key = date.dateKey;
            final count = heatmap[key] ?? 0;
            final isSelected =
                selectedDay != null && date.isSameDay(selectedDay!);
            final isToday = date.isToday;
            final isFuture = date.isAfter(DateTime.now().dateOnly);

            final intensity =
                isFuture || count == 0 ? 0.0 : (count / maxCount).clamp(0.1, 1.0);

            return GestureDetector(
              onTap: () => onDayTap(date),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : count > 0
                          ? AppColors.primary.withAlpha((intensity * 200).round())
                          : AppColors.primary.withAlpha(15),
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusSm),
                  border: isToday && !isSelected
                      ? Border.all(color: AppColors.primary, width: 2)
                      : null,
                ),
                child: Center(
                  child: Text(
                    '$day',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: isSelected
                          ? Colors.white
                          : count > 0
                              ? Colors.white
                              : AppColors.textSecondaryLight,
                      fontWeight: isToday
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
