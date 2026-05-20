/// Simple settings model stored via SharedPreferences (flat key-value, no SQL table needed).
class SettingsModel {
  final String themeMode; // 'light' | 'dark' | 'system'
  final bool notificationsEnabled;
  final String reminderTime; // 'HH:mm' e.g. '08:00'
  final bool hapticFeedback;
  final bool showCompletedHabits;

  const SettingsModel({
    this.themeMode = 'system',
    this.notificationsEnabled = true,
    this.reminderTime = '08:00',
    this.hapticFeedback = true,
    this.showCompletedHabits = true,
  });

  SettingsModel copyWith({
    String? themeMode,
    bool? notificationsEnabled,
    String? reminderTime,
    bool? hapticFeedback,
    bool? showCompletedHabits,
  }) {
    return SettingsModel(
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
      showCompletedHabits: showCompletedHabits ?? this.showCompletedHabits,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode,
        'notificationsEnabled': notificationsEnabled,
        'reminderTime': reminderTime,
        'hapticFeedback': hapticFeedback,
        'showCompletedHabits': showCompletedHabits,
      };

  factory SettingsModel.fromJson(Map<String, dynamic> json) => SettingsModel(
        themeMode: json['themeMode'] as String? ?? 'system',
        notificationsEnabled:
            json['notificationsEnabled'] as bool? ?? true,
        reminderTime: json['reminderTime'] as String? ?? '08:00',
        hapticFeedback: json['hapticFeedback'] as bool? ?? true,
        showCompletedHabits:
            json['showCompletedHabits'] as bool? ?? true,
      );
}
