import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../providers/calendar_provider.dart';
import '../../widgets/common/shimmer_loading.dart';
import 'widgets/calendar_heatmap.dart';
import 'widgets/day_detail_sheet.dart';

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(calendarMonthProvider);
    final heatmapAsync = ref.watch(calendarHeatmapProvider);
    final selectedDay = ref.watch(calendarSelectedDayProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.today_rounded),
            tooltip: 'Go to today',
            onPressed: () {
              final now = DateTime.now();
              ref.read(calendarMonthProvider.notifier).state =
                  DateTime(now.year, now.month, 1);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Month navigation
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.pagePaddingH,
              vertical: AppDimensions.sm,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: () {
                    final current = ref.read(calendarMonthProvider);
                    ref.read(calendarMonthProvider.notifier).state =
                        DateTime(current.year, current.month - 1, 1);
                  },
                ),
                Text(
                  DateFormat('MMMM yyyy').format(month),
                  style: AppTextStyles.h3,
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: () {
                    final current = ref.read(calendarMonthProvider);
                    ref.read(calendarMonthProvider.notifier).state =
                        DateTime(current.year, current.month + 1, 1);
                  },
                ),
              ],
            ),
          ),

          // Heatmap
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pagePaddingH),
              child: heatmapAsync.when(
                loading: () => Column(
                  children: List.generate(
                    5,
                    (_) => Padding(
                      padding: const EdgeInsets.only(
                          bottom: AppDimensions.xs),
                      child: ShimmerBox(
                          width: double.infinity,
                          height: 44,
                          borderRadius: 8),
                    ),
                  ),
                ),
                error: (e, _) => Center(
                  child: Text('Failed to load calendar: $e',
                      style: AppTextStyles.bodyMedium),
                ),
                data: (heatmap) {
                  final maxCount = heatmap.values.isEmpty
                      ? 1
                      : heatmap.values.reduce((a, b) => a > b ? a : b);
                  return CalendarHeatmap(
                    month: month,
                    heatmap: heatmap,
                    selectedDay: selectedDay,
                    maxCount: maxCount.clamp(1, 999),
                    onDayTap: (date) {
                      ref
                          .read(calendarSelectedDayProvider.notifier)
                          .state = date;
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => DayDetailSheet(date: date),
                      );
                    },
                  );
                },
              ),
            ),
          ),

          // Legend
          Padding(
            padding: const EdgeInsets.all(AppDimensions.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Less', style: AppTextStyles.labelSmall),
                const SizedBox(width: AppDimensions.sm),
                ...List.generate(5, (i) {
                  final alpha = ((i + 1) / 5 * 200).round();
                  return Container(
                    width: 16,
                    height: 16,
                    margin: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.xs),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(alpha),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
                const SizedBox(width: AppDimensions.sm),
                Text('More', style: AppTextStyles.labelSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
