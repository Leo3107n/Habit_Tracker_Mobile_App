import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../widgets/common/app_button.dart';
import 'widgets/onboarding_indicator.dart';
import 'widgets/onboarding_page.dart';

const _pages = [
  _OnboardingData(
    icon: Icons.track_changes_rounded,
    color: AppColors.primary,
    title: 'Build Better Habits',
    subtitle:
        'Track your daily habits and build streaks that keep you motivated every single day.',
  ),
  _OnboardingData(
    icon: Icons.bar_chart_rounded,
    color: AppColors.catLearning,
    title: 'Visualise Progress',
    subtitle:
        'Beautiful charts and heatmaps show exactly how consistent you have been over time.',
  ),
  _OnboardingData(
    icon: Icons.emoji_events_rounded,
    color: AppColors.warning,
    title: 'Earn Achievements',
    subtitle:
        'Unlock badges as you hit milestones. Stay motivated with streaks, goals, and rewards.',
  ),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefOnboardingDone, true);
    if (!mounted) return;
    context.go('/login');
  }

  void _next() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: AppConstants.animNormal,
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _finish,
                child: Text(
                  'Skip',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ),
            ),

            // Pages
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return OnboardingPageWidget(
                    icon: page.icon,
                    iconColor: page.color,
                    title: page.title,
                    subtitle: page.subtitle,
                  );
                },
              ),
            ),

            // Indicator + button
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.pagePaddingH,
                AppDimensions.md,
                AppDimensions.pagePaddingH,
                AppDimensions.xl,
              ),
              child: Column(
                children: [
                  OnboardingIndicator(
                    count: _pages.length,
                    current: _currentPage,
                  ),
                  const SizedBox(height: AppDimensions.lg),
                  AppButton(
                    label: isLast ? 'Get Started' : 'Next',
                    onPressed: _next,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingData {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _OnboardingData({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });
}
