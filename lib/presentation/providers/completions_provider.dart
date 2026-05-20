import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/injection_container.dart';
import '../../domain/entities/completion_entity.dart';
import '../../domain/entities/streak_info.dart';
import '../../domain/repositories/completion_repository.dart';
import '../../domain/usecases/completions/toggle_completion.dart';
import '../../domain/usecases/completions/get_completions_for_date.dart';
import '../../domain/usecases/completions/get_streak_info.dart';

// ── Repository provider ────────────────────────────────────────────────────
final completionRepositoryProvider = Provider<CompletionRepository>((ref) {
  return sl<CompletionRepository>();
});

// ── Use-case providers ─────────────────────────────────────────────────────
final toggleCompletionUseCaseProvider =
    Provider<ToggleCompletionUseCase>((ref) {
  return ToggleCompletionUseCase(ref.watch(completionRepositoryProvider));
});

final getCompletionsForDateUseCaseProvider =
    Provider<GetCompletionsForDateUseCase>((ref) {
  return GetCompletionsForDateUseCase(ref.watch(completionRepositoryProvider));
});

final getStreakInfoUseCaseProvider = Provider<GetStreakInfoUseCase>((ref) {
  return GetStreakInfoUseCase(ref.watch(completionRepositoryProvider));
});

// ── Selected date provider (drives the home screen date selector) ──────────
final selectedDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

// ── Completions for the selected date ─────────────────────────────────────
final completionsForDateProvider =
    StateNotifierProvider<CompletionsNotifier, CompletionsState>((ref) {
  final useCase = ref.watch(getCompletionsForDateUseCaseProvider);
  final toggleUseCase = ref.watch(toggleCompletionUseCaseProvider);
  final date = ref.watch(selectedDateProvider);
  return CompletionsNotifier(
    getCompletionsUseCase: useCase,
    toggleUseCase: toggleUseCase,
    date: date,
  )..loadCompletions();
});

// ── Streak info per habit (family) ─────────────────────────────────────────
final streakInfoProvider =
    FutureProvider.family<StreakInfo, String>((ref, habitId) async {
  final useCase = ref.watch(getStreakInfoUseCaseProvider);
  final result = await useCase(habitId);
  return result.fold(
    (failure) => StreakInfo.empty(habitId),
    (info) => info,
  );
});

// ── State ──────────────────────────────────────────────────────────────────
class CompletionsState {
  final List<CompletionEntity> completions;
  final bool isLoading;
  final String? error;

  const CompletionsState({
    this.completions = const [],
    this.isLoading = false,
    this.error,
  });

  /// Returns the set of habitIds completed on this date.
  Set<String> get completedHabitIds =>
      completions.map((c) => c.habitId).toSet();

  bool isHabitCompleted(String habitId) =>
      completedHabitIds.contains(habitId);

  CompletionsState copyWith({
    List<CompletionEntity>? completions,
    bool? isLoading,
    String? error,
  }) {
    return CompletionsState(
      completions: completions ?? this.completions,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class CompletionsNotifier extends StateNotifier<CompletionsState> {
  final GetCompletionsForDateUseCase getCompletionsUseCase;
  final ToggleCompletionUseCase toggleUseCase;
  final DateTime date;

  CompletionsNotifier({
    required this.getCompletionsUseCase,
    required this.toggleUseCase,
    required this.date,
  }) : super(const CompletionsState(isLoading: true));

  Future<void> loadCompletions() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await getCompletionsUseCase(date);
    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (completions) =>
          state = CompletionsState(completions: completions, isLoading: false),
    );
  }

  Future<void> toggle(String habitId) async {
    final result = await toggleUseCase(habitId, date);
    result.fold(
      (failure) => state = state.copyWith(error: failure.message),
      (completion) {
        if (completion == null) {
          // Removed
          state = state.copyWith(
            completions: state.completions
                .where((c) => c.habitId != habitId)
                .toList(),
          );
        } else {
          // Added
          state = state.copyWith(
            completions: [...state.completions, completion],
          );
        }
      },
    );
  }
}
