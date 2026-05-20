/// App-wide constants that don't belong to a specific domain.
class AppConstants {
  AppConstants._();

  static const String appName = 'Habit Tracker Pro';
  static const String appVersion = '1.0.0';

  // ── SQLite table names (kept for reference) ───────────────────────────────
  static const String habitBoxName = 'habits';
  static const String completionBoxName = 'completions';
  static const String userBoxName = 'userBox';
  static const String settingsBoxName = 'settingsBox';

  // ── SharedPreferences keys ─────────────────────────────────────────────────
  static const String prefCurrentUser = 'auth_current_user';
  static const String prefUsers = 'auth_users';
  static const String prefOnboardingDone = 'onboarding_done';
  static const String prefThemeMode = 'theme_mode';

  // ── Habit defaults ─────────────────────────────────────────────────────────
  static const String defaultCategoryId = 'general';
  static const String defaultColorHex = '#22C55E';
  static const String defaultIconName = 'check_circle';

  // ── Streak thresholds ──────────────────────────────────────────────────────
  static const int streakBronze = 7;
  static const int streakSilver = 30;
  static const int streakGold = 100;

  // ── Animation durations ────────────────────────────────────────────────────
  static const Duration animFast = Duration(milliseconds: 150);
  static const Duration animNormal = Duration(milliseconds: 300);
  static const Duration animSlow = Duration(milliseconds: 500);

  // ── Splash delay ───────────────────────────────────────────────────────────
  static const Duration splashDuration = Duration(seconds: 2);

  // ── Date formats ───────────────────────────────────────────────────────────
  static const String dateFormatDisplay = 'MMM d, yyyy';
  static const String dateFormatShort = 'MMM d';
  static const String dateFormatKey = 'yyyy-MM-dd';
}
