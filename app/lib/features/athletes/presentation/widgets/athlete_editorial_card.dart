import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/editorial_primitives.dart';
import '../../domain/athlete_models.dart';

/// Standard ITU-R BT.709 high-contrast grayscale matrix for B&W athlete imagery.
const List<double> kEditorialGrayscaleMatrix = <double>[
  0.2126, 0.7152, 0.0722, 0, -12, //
  0.2126, 0.7152, 0.0722, 0, -12, //
  0.2126, 0.7152, 0.0722, 0, -12, //
  0, 0, 0, 1, 0, //
];

/// Grayscale-filtered B&W Kinetic Editorial card with solid Signal Green
/// discipline tags, live Reality Scaler metrics, and optional fueling preview.
class AthleteEditorialCard extends StatelessWidget {
  const AthleteEditorialCard({
    required this.athlete,
    required this.tier,
    required this.showFuelingSplit,
    required this.onTap,
    super.key,
  });

  final AthleteProfile athlete;
  final RealityTier tier;
  final bool showFuelingSplit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final weeklySets = athlete.totalWeeklyScaledSets(tier);
    final avgRest = athlete.averageScaledRestSeconds(tier);
    final volPct = (athlete.volumeMultiplierFor(tier) * 100).round();
    final scaledFuel = athlete.fuelingSplit.scaledForTier(tier);

    return InkWell(
      key: Key('athlete_card_${athlete.slug}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // High-contrast grayscale-filtered B&W visual band + Signal Green tag overlay
            SizedBox(
              height: 152,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColorFiltered(
                    key: Key('grayscale_hero_${athlete.slug}'),
                    colorFilter: const ColorFilter.matrix(
                      kEditorialGrayscaleMatrix,
                    ),
                    child: AthletePhotoBackdrop(athlete: athlete),
                  ),
                  // Dark editorial scrim for legible monochrome typography
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x22000000), Color(0xCC0A0A0A)],
                      ),
                    ),
                  ),
                  // Signal Green discipline tag sits OUTSIDE grayscale filter so accent pops
                  Positioned(
                    top: 14,
                    left: 14,
                    child: SignalTag(label: athlete.discipline.label),
                  ),
                  Positioned(
                    top: 14,
                    right: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xCC0A0A0A),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: const Color(0x55FFFFFF)),
                      ),
                      child: Text(
                        athlete.sport.toUpperCase(),
                        style: textTheme.labelSmall?.copyWith(
                          color: const Color(0xFFFFFFFF),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 14,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          athlete.athleteName.toUpperCase(),
                          style: textTheme.headlineMedium?.copyWith(
                            color: const Color(0xFFFFFFFF),
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          athlete.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: const Color(0xFFD0D4D0),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Technical telemetry footer driven by Reality Scaler
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _MetricCell(
                        label: 'SCALED VOLUME',
                        value: '$weeklySets sets/wk',
                        valueKey: Key('athlete_volume_${athlete.slug}'),
                      ),
                      const SizedBox(width: 12),
                      _MetricCell(
                        label: 'AVG REST',
                        value: '${avgRest}s',
                        valueKey: Key('athlete_rest_${athlete.slug}'),
                      ),
                      const SizedBox(width: 12),
                      _MetricCell(
                        label: 'REALITY SCALE',
                        value: '${tier.label} $volPct%',
                        accent: true,
                      ),
                    ],
                  ),
                  if (showFuelingSplit && athlete.fuelingSplit.isAvailable) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(),
                    ),
                    Row(
                      key: Key('athlete_fueling_preview_${athlete.slug}'),
                      children: [
                        Icon(
                          Icons.bolt_rounded,
                          size: 15,
                          color: colors.accent,
                        ),
                        const SizedBox(width: 6),
                        Text('FUELING', style: textTheme.labelSmall),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${scaledFuel.dailyCalories} kcal · '
                            '${scaledFuel.proteinG}P / ${scaledFuel.carbsG}C / ${scaledFuel.fatG}F',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: textTheme.labelMedium?.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({
    required this.label,
    required this.value,
    this.accent = false,
    this.valueKey,
  });

  final String label;
  final String value;
  final bool accent;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: textTheme.labelSmall),
          const SizedBox(height: 3),
          Text(
            value,
            key: valueKey,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall?.copyWith(
              color: accent ? colors.accent : colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Offline-safe high-contrast athlete photo renderer using [CachedNetworkImage]
/// with a Kinetic monochrome monogram fallback whenever offline or loading.
class AthletePhotoBackdrop extends StatelessWidget {
  const AthletePhotoBackdrop({required this.athlete, super.key});

  final AthleteProfile athlete;

  @override
  Widget build(BuildContext context) {
    final url = athlete.imageUrl ?? athlete.heroImageUrl;
    if (url != null && url.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        memCacheWidth: 640,
        maxWidthDiskCache: 640,
        fadeInDuration: const Duration(milliseconds: 120),
        fadeOutDuration: const Duration(milliseconds: 120),
        placeholder: (_, _) => _EditorialArtLayer(athlete: athlete),
        errorWidget: (_, _, _) => _EditorialArtLayer(athlete: athlete),
      );
    }
    return _EditorialArtLayer(athlete: athlete);
  }
}

class _EditorialArtLayer extends StatelessWidget {
  const _EditorialArtLayer({required this.athlete});

  final AthleteProfile athlete;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3A3F3A), Color(0xFF1A1C1A), Color(0xFF0A0A0A)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _KineticGridPainter()),
          Positioned(
            right: 16,
            bottom: -14,
            child: Text(
              athlete.initials,
              style: const TextStyle(
                fontSize: 108,
                fontWeight: FontWeight.w900,
                letterSpacing: -6,
                color: Color(0x28FFFFFF),
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KineticGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = const Color(0x22FFFFFF)
      ..strokeWidth = 1;

    for (double x = 24; x < size.width; x += 44) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (double y = 24; y < size.height; y += 36) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    // Diagonal motion slash
    final slashPaint = Paint()
      ..color = const Color(0x30FFFFFF)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(size.width * 0.58, 0),
      Offset(size.width * 0.42, size.height),
      slashPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
