import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? color;
  final double? elevation;
  final BorderRadius? borderRadius;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.color,
    this.elevation,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor =
        color ?? (isDark ? AppColors.cardDark : AppColors.cardLight);
    final radius =
        borderRadius ?? BorderRadius.circular(AppDimensions.radiusLg);

    return Container(
      margin: margin ?? const EdgeInsets.only(bottom: AppDimensions.sm),
      child: Material(
        color: cardColor,
        borderRadius: radius,
        elevation: elevation ?? AppDimensions.elevationSm,
        shadowColor: Colors.black.withOpacity(0.08),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: padding ??
                const EdgeInsets.all(AppDimensions.md),
            child: child,
          ),
        ),
      ),
    );
  }
}
