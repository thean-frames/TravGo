import 'package:flutter/material.dart';

/// Rich offline-safe architectural/destination artwork card used in hotel
/// carousels, destination highlights, and detail galleries with Hero support.
class PhotoArtCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Color> palette;
  final IconData icon;
  final double? height;
  final BorderRadius? borderRadius;

  const PhotoArtCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.palette,
    this.icon = Icons.apartment_rounded,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final c1 = palette.isNotEmpty ? palette.first : const Color(0xFF0194F3);
    final c2 = palette.length > 1 ? palette[1] : const Color(0xFF38BDF8);

    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c1, c2],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Decorative layered architectural circles
            Positioned(
              right: -28,
              top: -28,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
            ),
            Positioned(
              left: -20,
              bottom: -34,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.09),
                ),
              ),
            ),
            // Center motif icon
            Center(
              child: Icon(
                icon,
                size: 56,
                color: Colors.white.withValues(alpha: 0.25),
              ),
            ),
            // Bottom gradient scrim with label
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 24, 12, 10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.58),
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color hexToColor(String hex) {
  final clean = hex.replaceAll('#', '');
  if (clean.length == 6) {
    return Color(int.parse('FF$clean', radix: 16));
  }
  return const Color(0xFF0194F3);
}
