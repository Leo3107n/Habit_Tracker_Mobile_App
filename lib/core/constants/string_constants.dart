/// UI-facing strings.
/// Centralising them here makes future localisation straightforward.
class Strings {
  Strings._();

  // ── General ────────────────────────────────────────────────────────────────
  static const String appName = 'Habit Tracker Pro';
  static const String ok = 'OK';
  static const String cancel = 'Cancel';
  static const String save = 'Save';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String retry = 'Retry';
  static const String loading = 'Loading…';
  static const String somethingWentWrong = 'Something went wrong. Please try again.';

  // ── Auth ───────────────────────────────────────────────────────────────────
  static const String login = 'Login';
  static const String signup = 'Sign Up';
  static const String logout = 'Logout';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String forgotPassword = 'Forgot Password?';
  static const String noAccount = "Don't have an account?";
  static const String haveAccount = 'Already have an account?';
  static const String welcomeBack = 'Welcome Back 👋';
  static const String createAccount = 'Create Account';
  static const String signupSuccess = 'Account created! Please log in.';

  // ── Home ───────────────────────────────────────────────────────────────────
  static const String myHabits = 'My Habits';
  static const String todayProgress = "Today's Progress";
  static const String noHabitsTitle = 'No habits yet';
  static const String noHabitsSubtitle = 'Start building better routines today 🚀';
  static const String createHabit = 'Create Habit';
  static const String createFirstHabit = 'Create your first habit';

  // ── Habit form ─────────────────────────────────────────────────────────────
  static const String habitName = 'Habit name';
  static const String habitDescription = 'Description (optional)';
  static const String habitFrequency = 'Frequency';
  static const String habitCategory = 'Category';
  static const String habitColor = 'Color';
  static const String habitIcon = 'Icon';
  static const String habitNameEmpty = 'Habit name cannot be empty';
  static const String habitNameTooLong = 'Habit name is too long (max 60 chars)';

  // ── Frequency labels ───────────────────────────────────────────────────────
  static const String freqDaily = 'Daily';
  static const String freqWeekly = 'Weekly';
  static const String freqMonthly = 'Monthly';
  static const String freqCustom = 'Custom';

  // ── Streak ─────────────────────────────────────────────────────────────────
  static const String currentStreak = 'Current Streak';
  static const String bestStreak = 'Best Streak';
  static const String days = 'days';
  static const String streakBroken = 'Streak broken — start again today!';

  // ── Errors ─────────────────────────────────────────────────────────────────
  static const String errorDatabase = 'Database error. Please restart the app.';
  static const String errorNetwork = 'No internet connection.';
  static const String errorUnknown = 'An unexpected error occurred.';
}
