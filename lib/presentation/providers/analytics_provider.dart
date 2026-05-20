import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/injection_container.dart';
import '../../domain/entities/analytics_data.dart';
import '../../domain/usecases/analytics/get_weekly_analytics.dart';
import '../../domain/usecases/analytics/get_monthly_analytics.dart';
import '../../domain/usecases/analytics/get_overall_stats.dart';

// ── Use-case providers ─────────────────────────────────────────────────────
final weeklyAnalyticsUseCaseProvider =
    Provider<GetWeeklyAnalyticsUseCase>((ref) => sl<GetWeeklyAnalyticsUseCase>());

final monthlyAnalyticsUseCaseProvider =
    Provider<GetMonthlyAnalyticsUseCase>((ref) => sl<GetMonthlyAnalyticsUseCase>());

final overallStatsUseCaseProvider =
    Provider<GetOverallStatsUseCase>((ref) => sl<GetOverallStatsUseCase>());

// ── Analytics tab selection ────────────────────────────────────────────────
enum AnalyticsPeriod { weekly, monthly }

final analyticsPeriodProvider =
    StateProvider<AnalyticsPeriod>((ref) => AnalyticsPeriod.weekly);

// ── Weekly analytics ───────────────────────────────────────────────────────
final weeklyAnalyticsProvider =
    FutureProvider.autoDispose<AnalyticsData>((ref) async {
  final useCase = ref.watch(weeklyAnalyticsUseCaseProvider);
  final result = await useCase();
  return result.fold(
    (_) => AnalyticsData.empty(),
    (data) => data,
  );
});

// ── Monthly analytics ──────────────────────────────────────────────────────
final monthlyAnalyticsProvider =
    FutureProvider.autoDispose<AnalyticsData>((ref) async {
  final useCase = ref.watch(monthlyAnalyticsUseCaseProvider);
  final result = await useCase();
  return result.fold(
    (_) => AnalyticsData.empty(),
    (data) => data,
  );
});

// ── Overall stats ──────────────────────────────────────────────────────────
final overallStatsProvider =
    FutureProvider.autoDispose<AnalyticsData>((ref) async {
  final useCase = ref.watch(overallStatsUseCaseProvider);
  final result = await useCase();
  return result.fold(
    (_) => AnalyticsData.empty(),
    (data) => data,
  );
});

// ── Active analytics (switches based on period) ────────────────────────────
final activeAnalyticsProvider =
    FutureProvider.autoDispose<AnalyticsData>((ref) async {
  final period = ref.watch(analyticsPeriodProvider);
  return period == AnalyticsPeriod.weekly
      ? await ref.watch(weeklyAnalyticsProvider.future)
      : await ref.watch(monthlyAnalyticsProvider.future);
});
