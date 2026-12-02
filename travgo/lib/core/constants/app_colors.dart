import 'package:flutter/material.dart';

/// Color tokens defined in the TravGo UI/UX Design Guidelines.
abstract final class AppColors {
  // Brand & CTA
  static const Color primary = Color(0xFF0194F3);
  static const Color primaryDark = Color(0xFF0076C7);
  static const Color primaryLight = Color(0xFFE6F4FE);
  static const Color secondaryCta = Color(0xFFFF5E1F);
  static const Color secondaryCtaDark = Color(0xFFE0480C);
  static const Color secondaryCtaLight = Color(0xFFFFEFE8);

  // Surfaces & Cards (Light)
  static const Color backgroundSurface = Color(0xFFF7F9FA);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE5E9EF);
  static const Color divider = Color(0xFFEDF1F5);

  // Surfaces & Cards (Dark)
  static const Color darkBackgroundSurface = Color(0xFF0F172A);
  static const Color darkCardSurface = Color(0xFF1E293B);
  static const Color darkElevatedSurface = Color(0xFF273449);
  static const Color darkBorder = Color(0xFF334155);

  // Status & Semantic
  static const Color success = Color(0xFF00AA5B);
  static const Color successLight = Color(0xFFE6F7EE);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFE11D48);
  static const Color errorLight = Color(0xFFFFE4E6);
  static const Color info = Color(0xFF0284C7);

  // Typography
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
}
