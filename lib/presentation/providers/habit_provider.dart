import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/di/injection_container.dart';
import '../../core/enums/habit_frequency.dart';
import '../../domain/entities/habit_entity.dart';
import '../../domain/usecases/habits/create_habit.dart';
import '../../domain/usecases/habits/delete_habit.dart';
import '../../domain/usecases/habits/get_habits.dart';
import '../../domain/usecases/habits/update_habit.dart';
import '../../domain/repositories/habit_repository.dart';

/// Repository provider (we will connect DI later)
final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  return sl<HabitRepository>();
});

final createHabitUseCaseProvider = Provider<CreateHabitUseCase>((ref) {
  final repo = ref.watch(habitRepositoryProvider);
  return CreateHabitUseCase(repo);
});

final getHabitsUseCaseProvider = Provider<GetHabitsUseCase>((ref) {
  final repo = ref.watch(habitRepositoryProvider);
  return GetHabitsUseCase(repo);
});

final updateHabitUseCaseProvider = Provider<UpdateHabitUseCase>((ref) {
  final repo = ref.watch(habitRepositoryProvider);
  return UpdateHabitUseCase(repo);
});

final deleteHabitUseCaseProvider = Provider<DeleteHabitUseCase>((ref) {
  final repo = ref.watch(habitRepositoryProvider);
  return DeleteHabitUseCase(repo);
});
final habitListProvider = StateNotifierProvider<HabitNotifier, HabitState>((ref) {
  final createHabitUseCase = ref.watch(createHabitUseCaseProvider);
  final getHabitsUseCase = ref.watch(getHabitsUseCaseProvider);
  final updateHabitUseCase = ref.watch(updateHabitUseCaseProvider);
  final deleteHabitUseCase = ref.watch(deleteHabitUseCaseProvider);
  return HabitNotifier(
    getHabitsUseCase: getHabitsUseCase,
    createHabitUseCase: createHabitUseCase,
    updateHabitUseCase: updateHabitUseCase,
    deleteHabitUseCase: deleteHabitUseCase,
  )..loadHabits();
});

class HabitState {
  final List<HabitEntity> habits;
  final bool isLoading;
  final String? error;

  const HabitState({
    this.habits = const [],
    this.isLoading = false,
    this.error,
  });

  HabitState copyWith({
    List<HabitEntity>? habits,
    bool? isLoading,
    String? error,
  }) {
    return HabitState(
      habits: habits ?? this.habits,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class HabitNotifier extends StateNotifier<HabitState> {
  final GetHabitsUseCase getHabitsUseCase;
  final CreateHabitUseCase createHabitUseCase;
  final UpdateHabitUseCase updateHabitUseCase;
  final DeleteHabitUseCase deleteHabitUseCase;
  final Uuid _uuid = const Uuid();

  HabitNotifier({
    required this.getHabitsUseCase,
    required this.createHabitUseCase,
    required this.updateHabitUseCase,
    required this.deleteHabitUseCase,
  }) : super(const HabitState(isLoading: true));

  Future<void> loadHabits() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await getHabitsUseCase();
    result.match(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (habits) => state = HabitState(habits: habits, isLoading: false),
    );
  }

  Future<bool> createHabit({
    required String title,
    HabitFrequency frequency = HabitFrequency.daily,
    String categoryId = 'health',
    String colorHex = '#22C55E',
    String iconName = 'check_circle',
    String description = '',
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      state = state.copyWith(error: 'Habit title cannot be empty');
      return false;
    }
    final newHabit = HabitEntity(
      id: _uuid.v4(),
      title: trimmedTitle,
      description: description,
      categoryId: categoryId,
      colorHex: colorHex,
      iconName: iconName,
      frequency: frequency,
      createdAt: DateTime.now(),
      isArchived: false,
    );

    final result = await createHabitUseCase(newHabit);

    return result.match(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (habit) {
        state = state.copyWith(
          habits: [...state.habits, habit],
          error: null,
        );
        return true;
      },
    );
  }

  Future<bool> updateHabit({
    required HabitEntity habit,
    required String title,
    required HabitFrequency frequency,
  }) async {
    final updatedHabit = HabitEntity(
      id: habit.id,
      title: title.trim(),
      description: habit.description,
      categoryId: habit.categoryId,
      colorHex: habit.colorHex,
      iconName: habit.iconName,
      frequency: frequency,
      createdAt: habit.createdAt,
      isArchived: habit.isArchived,
    );

    final result = await updateHabitUseCase(updatedHabit);
    return result.match(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (savedHabit) {
        final updatedHabits = state.habits
            .map((existing) => existing.id == savedHabit.id ? savedHabit : existing)
            .toList();
        state = state.copyWith(habits: updatedHabits, error: null);
        return true;
      },
    );
  }

  Future<bool> deleteHabit(String id) async {
    final result = await deleteHabitUseCase(id);
    return result.match(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (_) {
        state = state.copyWith(
          habits: state.habits.where((habit) => habit.id != id).toList(),
          error: null,
        );
        return true;
      },
    );
  }
}