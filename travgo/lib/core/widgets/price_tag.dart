import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../utils/formatters.dart';

/// Displays formatted IDR pricing with optional original strikethrough price.
class PriceTag extends StatelessWidget {
  final int price;
  final int? originalPrice;
  final String? suffix;
  final double fontSize;
  final CrossAxisAlignment alignment;
  final Color? color;

  const PriceTag({
    super.key,
    required this.price,
    this.originalPrice,
    this.suffix,
    this.fontSize = 16,
    this.alignment = CrossAxisAlignment.end,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final hasDiscount = originalPrice != null && originalPrice! > price;
    final priceColor = color ?? AppColors.secondaryCta;

    return Column(
      crossAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasDiscount)
          Text(
            Formatters.formatIdr(originalPrice!),
            style: TextStyle(
              fontSize: (fontSize - 5).clamp(10, 14).toDouble(),
              color: AppColors.textMuted,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: Formatters.formatIdr(price),
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w800,
                  color: priceColor,
                ),
              ),
              if (suffix != null)
                TextSpan(
                  text: ' $suffix',
                  style: TextStyle(
                    fontSize: (fontSize - 4).clamp(10, 13).toDouble(),
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).textTheme.bodySmall?.color ??
                        AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
