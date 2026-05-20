import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../../providers/habit_provider.dart';
import '../../providers/analytics_provider.dart';
import '../../widgets/common/animated_counter.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final habitState = ref.watch(habitListProvider);
    final overallAsync = ref.watch(overallStatsProvider);

    final email = authState.currentUserEmail ?? 'User';
    final displayName = email.split('@').first;
    final habitCount = habitState.habits.where((h) => !h.isArchived).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.pagePaddingH),
        children: [
          // Avatar + name
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: AppDimensions.avatarLg / 2,
                  backgroundColor: AppColors.primary.withAlpha(30),
                  child: Text(
                    displayName.isNotEmpty
                        ? displayName[0].toUpperCase()
                        : 'U',
                    style: AppTextStyles.h1
                        .copyWith(color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: AppDimensions.md),
                Text(displayName, style: AppTextStyles.h2),
                Text(email,
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textSecondaryLight)),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.lg),

          // Stats row
          overallAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (data) => Row(
              children: [
                _ProfileStat(
                  value: habitCount,
                  label: 'Habits',
                  icon: Icons.track_changes_rounded,
                  color: AppColors.primary,
                ),
                _ProfileStat(
                  value: data.totalCompletions,
                  label: 'Completions',
                  icon: Icons.check_circle_rounded,
                  color: AppColors.secondary,
                ),
                _ProfileStat(
                  value: data.currentStreak,
                  label: 'Streak',
                  icon: Icons.local_fire_department_rounded,
                  color: AppColors.warning,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.lg),

          const Divider(),
          const SizedBox(height: AppDimensions.sm),

          // Menu items
          _ProfileMenuItem(
            icon: Icons.bar_chart_rounded,
            label: 'Analytics',
            onTap: () => context.push('/analytics'),
          ),
          _ProfileMenuItem(
            icon: Icons.calendar_month_rounded,
            label: 'Calendar',
            onTap: () => context.push('/calendar'),
          ),
          _ProfileMenuItem(
            icon: Icons.settings_rounded,
            label: 'Settings',
            onTap: () => context.push('/settings'),
          ),
          const SizedBox(height: AppDimensions.sm),
          const Divider(),
          const SizedBox(height: AppDimensions.sm),

          // Logout
          _ProfileMenuItem(
            icon: Icons.logout_rounded,
            label: 'Logout',
            color: AppColors.error,
            onTap: () async {
              await ref.read(authProvider.notifier).logout();
              if (!context.mounted) return;
              context.go('/login');
            },
          ),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;
  final Color color;

  const _ProfileStat({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AppDimensions.xs),
        padding: const EdgeInsets.all(AppDimensions.md),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.cardLight,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: AppDimensions.iconSizeMd),
            const SizedBox(height: AppDimensions.xs),
            AnimatedCounter(
              value: value,
              style: AppTextStyles.h3.copyWith(color: color),
            ),
            Text(label, style: AppTextStyles.labelSmall),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _ProfileMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textPrimaryLight;
    return ListTile(
      leading: Icon(icon, color: c),
      title: Text(label,
          style: AppTextStyles.bodyLarge.copyWith(color: c)),
      trailing: color == null
          ? const Icon(Icons.chevron_right_rounded,
              color: AppColors.textHintLight)
          : null,
      onTap: onTap,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd)),
    );
  }
}
