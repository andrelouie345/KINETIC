import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/accent_presets.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../domain/muscle_load_calculator.dart';

/// Minimalist front-and-back vector body silhouette rendered via `flutter_svg`,
/// dynamically shaded along the active [AccentPreset] ramp with thin technical
/// callout lines pointing to the top muscles worked.
///
/// Optimized for 60fps mid/low-end rendering via bounded LRU SVG markup
/// memoization, isolated [RepaintBoundary], and pre-measured callout layout.
class BodySilhouetteSvg extends ConsumerWidget {
  const BodySilhouetteSvg({
    required this.heatmap,
    this.transparentMode = false,
    this.accentPresetOverride,
    super.key,
  });

  final MuscleHeatmapResult heatmap;
  final bool transparentMode;
  final AccentPreset? accentPresetOverride;

  static const double _svgWidth = 340;
  static const double _svgHeight = 270;
  static const int _maxCacheEntries = 32;

  static final LinkedHashMap<String, String> _svgMarkupCache =
      LinkedHashMap<String, String>();

  /// Exposed for performance & cache-hit verification in automated tests.
  static int get cachedSvgCount => _svgMarkupCache.length;

  static void clearCache() => _svgMarkupCache.clear();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchedPreset = ref.watch(accentPresetProvider);
    final activePreset = accentPresetOverride ?? watchedPreset;
    final svgMarkup = buildSvgMarkup(
      heatmap: heatmap,
      transparentMode: transparentMode,
      accentPreset: activePreset,
    );

    return RepaintBoundary(
      child: AspectRatio(
        aspectRatio: _svgWidth / _svgHeight,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SvgPicture.string(svgMarkup),
            CustomPaint(
              isComplex: true,
              painter: _TechnicalCalloutPainter(
                callouts: heatmap.topMuscles,
                transparentMode: transparentMode,
                accentColor: activePreset.darkColor,
                viewBoxSize: const Size(_svgWidth, _svgHeight),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _buildCacheKey({
    required MuscleHeatmapResult heatmap,
    required bool transparentMode,
    required AccentPreset accentPreset,
  }) {
    final buf = StringBuffer()
      ..write(accentPreset.keyName)
      ..write('|')
      ..write(transparentMode ? 'T' : 'S');
    for (final region in MuscleRegion.values) {
      final bucket = (heatmap.intensityFor(region) * 100).round();
      if (bucket > 0) {
        buf
          ..write('|')
          ..write(region.index)
          ..write(':')
          ..write(bucket);
      }
    }
    return buf.toString();
  }

  /// Generates (or returns cached) parameterized front-and-back SVG string.
  static String buildSvgMarkup({
    required MuscleHeatmapResult heatmap,
    required bool transparentMode,
    AccentPreset accentPreset = AccentPreset.signalGreen,
  }) {
    final cacheKey = _buildCacheKey(
      heatmap: heatmap,
      transparentMode: transparentMode,
      accentPreset: accentPreset,
    );
    final cached = _svgMarkupCache.remove(cacheKey);
    if (cached != null) {
      // Refresh LRU recency
      _svgMarkupCache[cacheKey] = cached;
      return cached;
    }

    String fillAttrs(MuscleRegion region) {
      final color = MuscleLoadCalculator.colorForIntensity(
        heatmap.intensityFor(region),
        transparentMode: transparentMode,
        accentPreset: accentPreset,
      );
      final hex = MuscleLoadCalculator.toSvgHex(color);
      final opacity = MuscleLoadCalculator.toSvgOpacity(color)
          .toStringAsFixed(2);
      return 'fill="$hex" fill-opacity="$opacity"';
    }

    final strokeHex = transparentMode ? '#FFFFFF' : '#434843';
    final outlineFill = transparentMode ? '#FFFFFF' : '#181A18';
    final outlineOpacity = transparentMode ? '0.12' : '0.95';
    final labelHex = transparentMode ? '#E0E4E0' : '#8E928E';

    final markup =
        '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 340 270">
  <text x="88" y="16" text-anchor="middle" fill="$labelHex" font-size="8" font-family="sans-serif" letter-spacing="1.6">ANTERIOR</text>
  <text x="252" y="16" text-anchor="middle" fill="$labelHex" font-size="8" font-family="sans-serif" letter-spacing="1.6">POSTERIOR</text>

  <!-- FRONT SILHOUETTE (x=88) -->
  <g stroke="$strokeHex" stroke-width="1.1" stroke-linejoin="round">
    <circle cx="88" cy="36" r="11" fill="$outlineFill" fill-opacity="$outlineOpacity" />
    <rect x="83" y="47" width="10" height="8" rx="3" fill="$outlineFill" fill-opacity="$outlineOpacity" />
    <path d="M68 56 L108 56 L118 66 L132 134 L122 138 L110 88 L106 144 L112 246 L96 246 L90 166 L86 166 L80 246 L64 246 L70 144 L66 88 L54 138 L44 134 L58 66 Z"
          fill="$outlineFill" fill-opacity="$outlineOpacity" />

    <ellipse cx="63" cy="66" rx="8" ry="9" ${fillAttrs(MuscleRegion.frontShoulders)} />
    <ellipse cx="113" cy="66" rx="8" ry="9" ${fillAttrs(MuscleRegion.frontShoulders)} />

    <path d="M70 62 L87 64 L87 86 L70 84 Z" ${fillAttrs(MuscleRegion.chest)} />
    <path d="M106 62 L89 64 L89 86 L106 84 Z" ${fillAttrs(MuscleRegion.chest)} />

    <ellipse cx="56" cy="95" rx="5.5" ry="13" ${fillAttrs(MuscleRegion.biceps)} />
    <ellipse cx="120" cy="95" rx="5.5" ry="13" ${fillAttrs(MuscleRegion.biceps)} />

    <ellipse cx="49" cy="124" rx="4.2" ry="12" ${fillAttrs(MuscleRegion.forearms)} />
    <ellipse cx="127" cy="124" rx="4.2" ry="12" ${fillAttrs(MuscleRegion.forearms)} />

    <path d="M70 89 L78 90 L77 132 L70 128 Z" ${fillAttrs(MuscleRegion.obliques)} />
    <path d="M106 89 L98 90 L99 132 L106 128 Z" ${fillAttrs(MuscleRegion.obliques)} />

    <rect x="80" y="90" width="16" height="42" rx="4" ${fillAttrs(MuscleRegion.abs)} />

    <path d="M70 144 L86 146 L84 202 L68 200 Z" ${fillAttrs(MuscleRegion.quads)} />
    <path d="M106 144 L90 146 L92 202 L108 200 Z" ${fillAttrs(MuscleRegion.quads)} />
  </g>

  <!-- BACK SILHOUETTE (x=252) -->
  <g stroke="$strokeHex" stroke-width="1.1" stroke-linejoin="round">
    <circle cx="252" cy="36" r="11" fill="$outlineFill" fill-opacity="$outlineOpacity" />
    <rect x="247" y="47" width="10" height="8" rx="3" fill="$outlineFill" fill-opacity="$outlineOpacity" />
    <path d="M232 56 L272 56 L282 66 L296 134 L286 138 L274 88 L270 144 L276 246 L260 246 L254 166 L250 166 L244 246 L228 246 L234 144 L230 88 L218 138 L208 134 L222 66 Z"
          fill="$outlineFill" fill-opacity="$outlineOpacity" />

    <path d="M242 54 L262 54 L270 72 L252 80 L234 72 Z" ${fillAttrs(MuscleRegion.traps)} />

    <ellipse cx="227" cy="67" rx="7.5" ry="8.5" ${fillAttrs(MuscleRegion.rearShoulders)} />
    <ellipse cx="277" cy="67" rx="7.5" ry="8.5" ${fillAttrs(MuscleRegion.rearShoulders)} />

    <path d="M232 76 L250 82 L248 112 L235 108 Z" ${fillAttrs(MuscleRegion.lats)} />
    <path d="M272 76 L254 82 L256 112 L269 108 Z" ${fillAttrs(MuscleRegion.lats)} />

    <ellipse cx="220" cy="96" rx="5.5" ry="13" ${fillAttrs(MuscleRegion.triceps)} />
    <ellipse cx="284" cy="96" rx="5.5" ry="13" ${fillAttrs(MuscleRegion.triceps)} />

    <rect x="243" y="108" width="18" height="24" rx="4" ${fillAttrs(MuscleRegion.lowerBack)} />

    <path d="M233 134 L251 134 L251 158 L234 156 Z" ${fillAttrs(MuscleRegion.glutes)} />
    <path d="M271 134 L253 134 L253 158 L270 156 Z" ${fillAttrs(MuscleRegion.glutes)} />

    <path d="M235 162 L250 162 L248 206 L234 204 Z" ${fillAttrs(MuscleRegion.hamstrings)} />
    <path d="M269 162 L254 162 L256 206 L270 204 Z" ${fillAttrs(MuscleRegion.hamstrings)} />

    <ellipse cx="240" cy="226" rx="5.5" ry="15" ${fillAttrs(MuscleRegion.calves)} />
    <ellipse cx="264" cy="226" rx="5.5" ry="15" ${fillAttrs(MuscleRegion.calves)} />
  </g>
</svg>
''';

    if (_svgMarkupCache.length >= _maxCacheEntries) {
      _svgMarkupCache.remove(_svgMarkupCache.keys.first);
    }
    _svgMarkupCache[cacheKey] = markup;
    return markup;
  }
}

class _TechnicalCalloutPainter extends CustomPainter {
  _TechnicalCalloutPainter({
    required this.callouts,
    required this.transparentMode,
    required this.accentColor,
    required this.viewBoxSize,
  });

  final List<MuscleCallout> callouts;
  final bool transparentMode;
  final Color accentColor;
  final Size viewBoxSize;

  @override
  void paint(Canvas canvas, Size size) {
    if (callouts.isEmpty) return;

    final sx = size.width / viewBoxSize.width;
    final sy = size.height / viewBoxSize.height;

    final linePaint = Paint()
      ..color = transparentMode
          ? const Color(0xCCFFFFFF)
          : accentColor.withValues(alpha: 0.78)
      ..strokeWidth = 0.9
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;

    final spineX = size.width * 0.50;
    final topY = size.height * 0.20;
    final stepY = size.height * 0.19;

    for (var i = 0; i < callouts.length; i++) {
      final item = callouts[i];
      final anchor = Offset(
        item.region.svgAnchor.dx * sx,
        item.region.svgAnchor.dy * sy,
      );
      final targetY = topY + (i * stepY);
      final isLeft = item.region.side == BodySide.front;
      final elbowX = isLeft ? spineX - 24 : spineX + 24;

      final path = Path()
        ..moveTo(anchor.dx, anchor.dy)
        ..lineTo(elbowX, targetY)
        ..lineTo(spineX, targetY);
      canvas.drawPath(path, linePaint);

      canvas.drawCircle(anchor, 2.8, dotPaint);

      final textPainter = TextPainter(
        text: TextSpan(
          text: '${item.region.label.toUpperCase()} ${item.percent}%',
          style: TextStyle(
            color: const Color(0xFFFFFFFF),
            fontSize: 8.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            backgroundColor: transparentMode
                ? const Color(0xB80A0A0A)
                : const Color(0xE6161716),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final labelOffset = Offset(
        spineX - (textPainter.width / 2),
        targetY - textPainter.height - 3,
      );
      textPainter.paint(canvas, labelOffset);
    }
  }

  @override
  bool shouldRepaint(covariant _TechnicalCalloutPainter oldDelegate) {
    return oldDelegate.callouts != callouts ||
        oldDelegate.transparentMode != transparentMode ||
        oldDelegate.accentColor != accentColor;
  }
}
