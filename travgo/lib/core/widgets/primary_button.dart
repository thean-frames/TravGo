import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

enum PrimaryButtonVariant { cta, brand, outline }

/// Reusable primary CTA button matching TravGo's orange/blue button system.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final PrimaryButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final double height;
  final EdgeInsetsGeometry? padding;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = PrimaryButtonVariant.cta,
    this.isLoading = false,
    this.icon,
    this.height = 48,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = switch (variant) {
      PrimaryButtonVariant.cta => AppColors.secondaryCta,
      PrimaryButtonVariant.brand => AppColors.primary,
      PrimaryButtonVariant.outline => Colors.transparent,
    };

    final fgColor = switch (variant) {
      PrimaryButtonVariant.cta => Colors.white,
      PrimaryButtonVariant.brand => Colors.white,
      PrimaryButtonVariant.outline => AppColors.primary,
    };

    if (variant == PrimaryButtonVariant.outline) {
      return SizedBox(
        height: height,
        child: OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: fgColor,
            side: const BorderSide(color: AppColors.primary, width: 1.4),
            padding: padding ?? const EdgeInsets.symmetric(horizontal: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: _buildChild(fgColor),
        ),
      );
    }

    return SizedBox(
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          disabledBackgroundColor: bgColor.withValues(alpha: 0.5),
          disabledForegroundColor: Colors.white70,
          elevation: 0,
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: _buildChild(fgColor),
      ),
    );
  }

  Widget _buildChild(Color fgColor) {
    if (isLoading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(fgColor),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}
