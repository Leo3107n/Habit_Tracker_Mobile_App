import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/enums/habit_category.dart';
import '../../../core/enums/habit_frequency.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../providers/habit_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/app_text_field.dart';
import 'widgets/category_selector.dart';
import 'widgets/color_picker.dart';
import 'widgets/frequency_selector.dart';

class CreateHabitPage extends ConsumerStatefulWidget {
  const CreateHabitPage({super.key});

  @override
  ConsumerState<CreateHabitPage> createState() => _CreateHabitPageState();
}

class _CreateHabitPageState extends ConsumerState<CreateHabitPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  HabitFrequency _frequency = HabitFrequency.daily;
  HabitCategory _category = HabitCategory.health;
  Color _color = AppColors.primary;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final success = await ref.read(habitListProvider.notifier).createHabit(
          title: _titleController.text,
          frequency: _frequency,
          categoryId: _category.id,
          colorHex: AppColors.toHex(_color),
          iconName: _category.icon.codePoint.toString(),
          description: _descController.text.trim(),
        );

    if (!mounted) return;
    if (success) {
      AppSnackbar.success(context, 'Habit created!');
      context.pop();
    } else {
      AppSnackbar.error(
          context, ref.read(habitListProvider).error ?? 'Failed to create habit');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(habitListProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Habit'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pagePaddingH,
            vertical: AppDimensions.pagePaddingV,
          ),
          children: [
            // ── Name ──────────────────────────────────────────────────────
            AppTextField(
              controller: _titleController,
              label: 'Habit name',
              hint: 'e.g. Morning run, Read 20 pages…',
              prefixIcon: Icons.edit_rounded,
              validator: Validators.habitName,
              textInputAction: TextInputAction.next,
              maxLength: 60,
            ),
            const SizedBox(height: AppDimensions.md),

            // ── Description ───────────────────────────────────────────────
            AppTextField(
              controller: _descController,
              label: 'Description (optional)',
              hint: 'Why does this habit matter to you?',
              prefixIcon: Icons.notes_rounded,
              maxLines: 2,
              maxLength: 200,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: AppDimensions.lg),

            // ── Frequency ─────────────────────────────────────────────────
            FrequencySelector(
              selected: _frequency,
              onChanged: (f) => setState(() => _frequency = f),
            ),
            const SizedBox(height: AppDimensions.lg),

            // ── Category ──────────────────────────────────────────────────
            CategorySelector(
              selected: _category,
              onChanged: (c) => setState(() {
                _category = c;
                _color = c.color; // sync color to category default
              }),
            ),
            const SizedBox(height: AppDimensions.lg),

            // ── Color ─────────────────────────────────────────────────────
            HabitColorPicker(
              selected: _color,
              onChanged: (c) => setState(() => _color = c),
            ),
            const SizedBox(height: AppDimensions.xl),

            // ── Preview card ──────────────────────────────────────────────
            _PreviewCard(
              title: _titleController.text.isEmpty
                  ? 'Your habit name'
                  : _titleController.text,
              category: _category,
              color: _color,
            ),
            const SizedBox(height: AppDimensions.lg),

            // ── Submit ────────────────────────────────────────────────────
            AppButton(
              label: 'Create Habit',
              isLoading: isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: AppDimensions.md),
          ],
        ),
      ),
    );
  }
}

// ── Preview card ─────────────────────────────────────────────────────────────

class _PreviewCard extends StatelessWidget {
  final String title;
  final HabitCategory category;
  final Color color;

  const _PreviewCard({
    required this.title,
    required this.category,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.md),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            ),
            child: Icon(category.icon, color: color),
          ),
          const SizedBox(width: AppDimensions.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AppTextStyles.h4,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(category.label,
                    style:
                        AppTextStyles.labelSmall.copyWith(color: color)),
              ],
            ),
          ),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(0.4), width: 2),
            ),
          ),
        ],
      ),
    );
  }
}
