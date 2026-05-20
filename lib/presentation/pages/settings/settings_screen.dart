import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // ── Appearance ─────────────────────────────────────────────────
          _SectionHeader(title: 'Appearance'),
          _SettingsTile(
            icon: Icons.palette_rounded,
            title: 'Theme',
            subtitle: _themeLabel(settings.themeMode),
            onTap: () => _showThemePicker(context, ref, settings.themeMode),
          ),

          // ── Notifications ──────────────────────────────────────────────
          _SectionHeader(title: 'Notifications'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_rounded,
                color: AppColors.primary),
            title: Text('Enable Notifications',
                style: AppTextStyles.bodyLarge),
            subtitle: Text('Daily habit reminders',
                style: AppTextStyles.bodySmall),
            value: settings.notificationsEnabled,
            activeColor: AppColors.primary,
            onChanged: (v) => notifier.setNotificationsEnabled(v),
          ),
          if (settings.notificationsEnabled)
            _SettingsTile(
              icon: Icons.access_time_rounded,
              title: 'Reminder Time',
              subtitle: settings.reminderTime,
              onTap: () => _showTimePicker(context, ref, settings.reminderTime),
            ),

          // ── Habits ─────────────────────────────────────────────────────
          _SectionHeader(title: 'Habits'),
          SwitchListTile(
            secondary: const Icon(Icons.check_circle_rounded,
                color: AppColors.primary),
            title: Text('Show Completed Habits',
                style: AppTextStyles.bodyLarge),
            subtitle: Text('Keep completed habits visible in the list',
                style: AppTextStyles.bodySmall),
            value: settings.showCompletedHabits,
            activeColor: AppColors.primary,
            onChanged: (v) => notifier.setShowCompletedHabits(v),
          ),

          // ── Feedback ───────────────────────────────────────────────────
          _SectionHeader(title: 'Feedback'),
          SwitchListTile(
            secondary: const Icon(Icons.vibration_rounded,
                color: AppColors.primary),
            title: Text('Haptic Feedback', style: AppTextStyles.bodyLarge),
            subtitle: Text('Vibrate on habit completion',
                style: AppTextStyles.bodySmall),
            value: settings.hapticFeedback,
            activeColor: AppColors.primary,
            onChanged: (v) => notifier.setHapticFeedback(v),
          ),

          // ── About ──────────────────────────────────────────────────────
          _SectionHeader(title: 'About'),
          _SettingsTile(
            icon: Icons.info_outline_rounded,
            title: 'Version',
            subtitle: '1.0.0',
          ),
        ],
      ),
    );
  }

  String _themeLabel(String mode) {
    switch (mode) {
      case 'light':
        return 'Light';
      case 'dark':
        return 'Dark';
      default:
        return 'System default';
    }
  }

  void _showThemePicker(
      BuildContext context, WidgetRef ref, String current) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXl)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(AppDimensions.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Choose Theme', style: AppTextStyles.h3),
            const SizedBox(height: AppDimensions.md),
            for (final option in [
              ('system', 'System default', Icons.brightness_auto_rounded),
              ('light', 'Light', Icons.light_mode_rounded),
              ('dark', 'Dark', Icons.dark_mode_rounded),
            ])
              ListTile(
                leading: Icon(option.$3,
                    color: option.$1 == current
                        ? AppColors.primary
                        : null),
                title: Text(option.$2),
                trailing: option.$1 == current
                    ? const Icon(Icons.check_rounded,
                        color: AppColors.primary)
                    : null,
                onTap: () {
                  ref
                      .read(settingsProvider.notifier)
                      .setThemeMode(option.$1);
                  Navigator.of(context).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showTimePicker(
      BuildContext context, WidgetRef ref, String current) async {
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 8,
      minute: int.tryParse(parts[1]) ?? 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      final formatted =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      ref.read(settingsProvider.notifier).setReminderTime(formatted);
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.pagePaddingH,
        AppDimensions.md,
        AppDimensions.pagePaddingH,
        AppDimensions.xs,
      ),
      child: Text(
        title.toUpperCase(),
        style: AppTextStyles.labelSmall.copyWith(
          color: AppColors.textSecondaryLight,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: AppTextStyles.bodyLarge),
      subtitle: subtitle != null
          ? Text(subtitle!, style: AppTextStyles.bodySmall)
          : null,
      trailing: onTap != null
          ? const Icon(Icons.chevron_right_rounded,
              color: AppColors.textHintLight)
          : null,
      onTap: onTap,
    );
  }
}
