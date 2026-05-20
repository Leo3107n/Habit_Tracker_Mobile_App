/// Typed references to every asset in the project.
/// Avoids typos from raw string paths scattered across the codebase.
class AssetPaths {
  AssetPaths._();

  // ── Animations (Lottie) ────────────────────────────────────────────────────
  static const String animOnboarding1 = 'assets/animations/onboarding_1.json';
  static const String animOnboarding2 = 'assets/animations/onboarding_2.json';
  static const String animOnboarding3 = 'assets/animations/onboarding_3.json';
  static const String animCelebration = 'assets/animations/celebration.json';
  static const String animEmptyState = 'assets/animations/empty_state.json';

  // ── Icons ──────────────────────────────────────────────────────────────────
  static const String iconApp = 'assets/icons/app_icon.png';

  // ── Images ─────────────────────────────────────────────────────────────────
  static const String imgGoogleLogo = 'assets/images/google_logo.png';
  static const String imgAppleLogo = 'assets/images/apple_logo.png';
  static const String imgDefaultAvatar = 'assets/images/default_avatar.png';
}
