/// Named route constants — use these instead of raw strings in [GoRouter].
class RouteNames {
  RouteNames._();

  static const String splash = 'splash';
  static const String onboarding = 'onboarding';
  static const String login = 'login';
  static const String signup = 'signup';
  static const String forgotPassword = 'forgotPassword';
  static const String home = 'home';
  static const String createHabit = 'createHabit';
  static const String habitDetail = 'habitDetail';
  static const String calendar = 'calendar';
  static const String analytics = 'analytics';
  static const String achievements = 'achievements';
  static const String profile = 'profile';
  static const String settings = 'settings';
}

/// Route path constants.
class RoutePaths {
  RoutePaths._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String createHabit = '/create-habit';
  static const String habitDetail = '/habit/:id';
  static const String calendar = '/calendar';
  static const String analytics = '/analytics';
  static const String achievements = '/achievements';
  static const String profile = '/profile';
  static const String settings = '/settings';
}
