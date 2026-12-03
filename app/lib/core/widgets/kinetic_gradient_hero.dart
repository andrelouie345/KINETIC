import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Standard ITU-R BT.709 high-contrast grayscale matrix for Kinetic Editorial B&W photography.
const List<double> kKineticGrayscaleMatrix = <double>[
  0.2126, 0.7152, 0.0722, 0, -12, //
  0.2126, 0.7152, 0.0722, 0, -12, //
  0.2126, 0.7152, 0.0722, 0, -12, //
  0, 0, 0, 1, 0, //
];

/// Reusable Kinetic Editorial hero container rendering a high-contrast B&W
/// athletic photo under a directional gradient scrim — fading from a subtle
/// Signal Green (`#00E676`) tint at the top into solid `#0A0A0A` (Dark) or
/// `#F4F5F4` (Light) at the bottom so headlines and stats remain 100% legible.
class KineticGradientHero extends StatelessWidget {
  const KineticGradientHero({
    required this.child,
    this.imageUrl,
    this.fallbackLayer,
    this.height,
    this.padding = EdgeInsets.zero,
    this.borderRadius = BorderRadius.zero,
    this.border,
    this.forceDark = false,
    this.selectedHighlight = false,
    this.photoAlignment = const Alignment(0, -0.2),
    this.bottomColor,
    this.grayscaleKey,
    super.key,
  });

  final Widget child;
  final String? imageUrl;
  final Widget? fallbackLayer;
  final double? height;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final BoxBorder? border;
  final bool forceDark;
  final bool selectedHighlight;
  final Alignment photoAlignment;
  final Color? bottomColor;
  final Key? grayscaleKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = forceDark || Theme.of(context).brightness == Brightness.dark;
    final bottomSolid =
        bottomColor ??
        (isDark ? const Color(0xFF0A0A0A) : const Color(0xFFF4F5F4));
    final upperMidScrim = bottomSolid.withValues(alpha: isDark ? 0.22 : 0.26);
    final lowerMidScrim = bottomSolid.withValues(alpha: isDark ? 0.68 : 0.74);
    final topTint = (isDark ? const Color(0xFF00E676) : colors.accent)
        .withValues(alpha: selectedHighlight ? 0.34 : (isDark ? 0.16 : 0.14));

    final fallback =
        fallbackLayer ?? _KineticHeroMonochromeFallback(isDark: isDark);
    final url = imageUrl?.trim();

    Widget photoLayer;
    if (url != null && url.isNotEmpty) {
      photoLayer = CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        alignment: photoAlignment,
        memCacheWidth: 720,
        maxWidthDiskCache: 720,
        fadeInDuration: const Duration(milliseconds: 120),
        fadeOutDuration: const Duration(milliseconds: 120),
        placeholder: (_, _) => fallback,
        errorWidget: (_, _, _) => fallback,
      );
    } else {
      photoLayer = fallback;
    }

    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: bottomSolid,
        borderRadius: borderRadius,
        border: border,
      ),
      child: Stack(
        fit: height != null ? StackFit.expand : StackFit.passthrough,
        children: [
          Positioned.fill(
            child: ColorFiltered(
              key: grayscaleKey,
              colorFilter: const ColorFilter.matrix(kKineticGrayscaleMatrix),
              child: photoLayer,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.34, 0.72, 1.0],
                  colors: [topTint, upperMidScrim, lowerMidScrim, bottomSolid],
                ),
              ),
            ),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}

class _KineticHeroMonochromeFallback extends StatelessWidget {
  const _KineticHeroMonochromeFallback({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF343834), Color(0xFF1A1D1A), Color(0xFF0A0A0A)]
              : const [Color(0xFFDDE2DD), Color(0xFFEAECEA), Color(0xFFF4F5F4)],
        ),
      ),
      child: CustomPaint(painter: _HeroGridPainter(isDark: isDark)),
    );
  }
}

class _HeroGridPainter extends CustomPainter {
  const _HeroGridPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = isDark ? const Color(0x1CFFFFFF) : const Color(0x14000000)
      ..strokeWidth = 1;

    for (double x = 28; x < size.width; x += 44) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (double y = 24; y < size.height; y += 36) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    final slashPaint = Paint()
      ..color = isDark ? const Color(0x28FFFFFF) : const Color(0x1C000000)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(size.width * 0.65, 0),
      Offset(size.width * 0.45, size.height),
      slashPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _HeroGridPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
