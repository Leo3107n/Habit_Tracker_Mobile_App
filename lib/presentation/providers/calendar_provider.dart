import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/extensions/date_extensions.dart';
import '../../domain/entities/completion_entity.dart';
import 'completions_provider.dart';
final calendarMonthProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, 1);
});

// ── All completions for the focused month ─────────────────────────────────
final monthCompletionsProvider =
    FutureProvider.autoDispose<List<CompletionEntity>>((ref) async {
  final month = ref.watch(calendarMonthProvider);
  final repo = ref.watch(completionRepositoryProvider);

  final start = DateTime(month.year, month.month, 1);
  final end = DateTime(month.year, month.month + 1, 0); // last day of month

  // Fetch completions for every day in the month
  final results = <CompletionEntity>[];
  for (var d = start; !d.isAfter(end); d = d.add(const Duration(days: 1))) {
    final r = await repo.getCompletionsForDate(d);
    r.fold((_) {}, (list) => results.addAll(list));
  }
  return results;
});

// ── Heatmap: date → completion count ──────────────────────────────────────
final calendarHeatmapProvider =
    FutureProvider.autoDispose<Map<String, int>>((ref) async {
  final completions = await ref.watch(monthCompletionsProvider.future);
  final map = <String, int>{};
  for (final c in completions) {
    final key = c.completedAt.dateOnly.dateKey;
    map[key] = (map[key] ?? 0) + 1;
  }
  return map;
});

// ── Selected day detail ────────────────────────────────────────────────────
final calendarSelectedDayProvider = StateProvider<DateTime?>((ref) => null);

final selectedDayCompletionsProvider =
    FutureProvider.autoDispose<List<CompletionEntity>>((ref) async {
  final day = ref.watch(calendarSelectedDayProvider);
  if (day == null) return [];
  final repo = ref.watch(completionRepositoryProvider);
  final result = await repo.getCompletionsForDate(day);
  return result.fold((_) => [], (list) => list);
});
