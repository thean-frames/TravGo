import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

enum StatusBadgeTone { success, warning, info, error, promo }

/// Reusable pill badge for Refundable, Lunas, Promo, and status labels.
class StatusBadge extends StatelessWidget {
  final String label;
  final StatusBadgeTone tone;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusBadgeTone.success,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (bg, fg) = switch (tone) {
      StatusBadgeTone.success => (
          isDark
              ? AppColors.success.withValues(alpha: 0.2)
              : AppColors.successLight,
          AppColors.success,
        ),
      StatusBadgeTone.warning => (
          isDark
              ? AppColors.warning.withValues(alpha: 0.2)
              : AppColors.warningLight,
          isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309),
        ),
      StatusBadgeTone.info => (
          isDark
              ? AppColors.primary.withValues(alpha: 0.2)
              : AppColors.primaryLight,
          AppColors.primary,
        ),
      StatusBadgeTone.error => (
          isDark
              ? AppColors.error.withValues(alpha: 0.2)
              : AppColors.errorLight,
          AppColors.error,
        ),
      StatusBadgeTone.promo => (
          isDark
              ? AppColors.secondaryCta.withValues(alpha: 0.2)
              : AppColors.secondaryCtaLight,
          AppColors.secondaryCta,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
