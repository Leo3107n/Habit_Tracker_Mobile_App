import 'package:flutter/material.dart';

/// Central color palette for Habit Tracker Pro.
/// All UI colors should reference this class — never hardcode hex values elsewhere.
class AppColors {
  AppColors._();

  // ── Brand ──────────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF22C55E);
  static const Color primaryDark = Color(0xFF16A34A);
  static const Color primaryLight = Color(0xFF4ADE80);
  static const Color secondary = Color(0xFF10B981);

  // ── Backgrounds ────────────────────────────────────────────────────────────
  static const Color backgroundLight = Color(0xFFF0FDF4);
  static const Color backgroundDark = Color(0xFF052E16);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF0F3D22);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF134E2A);

  // ── Text ───────────────────────────────────────────────────────────────────
  static const Color textPrimaryLight = Color(0xFF14532D);
  static const Color textPrimaryDark = Color(0xFFF0FDF4);
  static const Color textSecondaryLight = Color(0xFF4B7A5E);
  static const Color textSecondaryDark = Color(0xFF86EFAC);
  static const Color textHintLight = Color(0xFF9CA3AF);
  static const Color textHintDark = Color(0xFF6B7280);

  // ── Semantic ───────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // ── Habit category colors ──────────────────────────────────────────────────
  static const Color catHealth = Color(0xFF22C55E);
  static const Color catFitness = Color(0xFFEF4444);
  static const Color catMindfulness = Color(0xFF8B5CF6);
  static const Color catLearning = Color(0xFF3B82F6);
  static const Color catProductivity = Color(0xFFF59E0B);
  static const Color catSocial = Color(0xFFEC4899);
  static const Color catFinance = Color(0xFF10B981);
  static const Color catOther = Color(0xFF6B7280);

  // ── Utility ────────────────────────────────────────────────────────────────
  static const Color divider = Color(0xFFE5E7EB);
  static const Color dividerDark = Color(0xFF1F4D2E);
  static const Color shimmerBase = Color(0xFFE5E7EB);
  static const Color shimmerHighlight = Color(0xFFF9FAFB);
  static const Color overlay = Color(0x80000000);

  /// Returns a [Color] from a hex string like `#22C55E` or `22C55E`.
  static Color fromHex(String hex) {
    final buffer = StringBuffer();
    if (hex.length == 6 || hex.length == 7) buffer.write('ff');
    buffer.write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  /// Converts a [Color] to a hex string like `#22C55E`.
  static String toHex(Color color) {
    final argb = color.toARGB32();
    return '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }
}
