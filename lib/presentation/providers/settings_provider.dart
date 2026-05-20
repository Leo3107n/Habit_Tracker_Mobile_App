import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/injection_container.dart';
import '../../data/datasources/local/settings_local_datasource.dart';
import '../../data/models/settings_model.dart';
import 'theme_provider.dart';

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsModel>((ref) {
  return SettingsNotifier(
    dataSource: sl<SettingsLocalDataSource>(),
    ref: ref,
  )..load();
});

class SettingsNotifier extends StateNotifier<SettingsModel> {
  final SettingsLocalDataSource dataSource;
  final Ref ref;

  SettingsNotifier({required this.dataSource, required this.ref})
      : super(const SettingsModel());

  Future<void> load() async {
    final settings = await dataSource.getSettings();
    state = settings;
    // Sync theme with ThemeModeNotifier
    final mode = switch (settings.themeMode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    ref.read(themeModeProvider.notifier).setTheme(mode);
  }

  Future<void> setThemeMode(String mode) async {
    state = state.copyWith(themeMode: mode);
    await dataSource.saveSettings(state);
    final themeMode = switch (mode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    ref.read(themeModeProvider.notifier).setTheme(themeMode);
  }

  Future<void> setNotificationsEnabled(bool value) async {
    state = state.copyWith(notificationsEnabled: value);
    await dataSource.saveSettings(state);
  }

  Future<void> setReminderTime(String time) async {
    state = state.copyWith(reminderTime: time);
    await dataSource.saveSettings(state);
  }

  Future<void> setHapticFeedback(bool value) async {
    state = state.copyWith(hapticFeedback: value);
    await dataSource.saveSettings(state);
  }

  Future<void> setShowCompletedHabits(bool value) async {
    state = state.copyWith(showCompletedHabits: value);
    await dataSource.saveSettings(state);
  }
}
