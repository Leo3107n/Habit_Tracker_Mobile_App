import 'package:get_it/get_it.dart';
import '../../data/datasources/local/app_database.dart';
import '../../data/datasources/local/completion_local_datasource.dart';
import '../../data/datasources/local/habit_local_datasource.dart';
import '../../data/datasources/local/settings_local_datasource.dart';
import '../../data/repositories/completion_repository_impl.dart';
import '../../data/repositories/habit_repository_impl.dart';
import '../../domain/repositories/completion_repository.dart';
import '../../domain/repositories/habit_repository.dart';
import '../../domain/usecases/analytics/get_monthly_analytics.dart';
import '../../domain/usecases/analytics/get_overall_stats.dart';
import '../../domain/usecases/analytics/get_weekly_analytics.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ── Database ───────────────────────────────────────────────────────────────
  if (!sl.isRegistered<AppDatabase>()) {
    final db = AppDatabase();
    await db.init();
    sl.registerLazySingleton<AppDatabase>(() => db);
  }

  // ── Data sources ───────────────────────────────────────────────────────────
  if (!sl.isRegistered<HabitLocalDataSource>()) {
    sl.registerLazySingleton<HabitLocalDataSource>(
      () => HabitLocalDataSourceImpl(sl<AppDatabase>()),
    );
  }

  if (!sl.isRegistered<CompletionLocalDataSource>()) {
    sl.registerLazySingleton<CompletionLocalDataSource>(
      () => CompletionLocalDataSourceImpl(sl<AppDatabase>()),
    );
  }

  if (!sl.isRegistered<SettingsLocalDataSource>()) {
    sl.registerLazySingleton<SettingsLocalDataSource>(
      () => SettingsLocalDataSourceImpl(),
    );
  }

  // ── Repositories ───────────────────────────────────────────────────────────
  if (!sl.isRegistered<HabitRepository>()) {
    sl.registerLazySingleton<HabitRepository>(
      () => HabitRepositoryImpl(localDataSource: sl<HabitLocalDataSource>()),
    );
  }

  if (!sl.isRegistered<CompletionRepository>()) {
    sl.registerLazySingleton<CompletionRepository>(
      () => CompletionRepositoryImpl(
          localDataSource: sl<CompletionLocalDataSource>()),
    );
  }

  // ── Analytics use cases ────────────────────────────────────────────────────
  if (!sl.isRegistered<GetWeeklyAnalyticsUseCase>()) {
    sl.registerLazySingleton<GetWeeklyAnalyticsUseCase>(
      () => GetWeeklyAnalyticsUseCase(
        habitRepository: sl<HabitRepository>(),
        completionRepository: sl<CompletionRepository>(),
      ),
    );
  }

  if (!sl.isRegistered<GetMonthlyAnalyticsUseCase>()) {
    sl.registerLazySingleton<GetMonthlyAnalyticsUseCase>(
      () => GetMonthlyAnalyticsUseCase(
        habitRepository: sl<HabitRepository>(),
        completionRepository: sl<CompletionRepository>(),
      ),
    );
  }

  if (!sl.isRegistered<GetOverallStatsUseCase>()) {
    sl.registerLazySingleton<GetOverallStatsUseCase>(
      () => GetOverallStatsUseCase(
        habitRepository: sl<HabitRepository>(),
        completionRepository: sl<CompletionRepository>(),
      ),
    );
  }
}
