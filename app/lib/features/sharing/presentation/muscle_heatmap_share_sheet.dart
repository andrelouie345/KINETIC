import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/accent_presets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../core/widgets/editorial_primitives.dart';
import '../../profile/application/user_profile_provider.dart';
import '../data/share_card_exporter.dart';
import '../domain/muscle_load_calculator.dart';
import 'widgets/body_silhouette_svg.dart';

enum ShareCardStyle { solidDark, transparentSticker }

/// Post-Workout Muscle Heatmap Share Card sheet with Solid Dark Card vs.
/// Transparent Sticker Overlay toggle and high-res PNG export via
/// `RepaintBoundary` + `share_plus`.
class MuscleHeatmapShareSheet extends ConsumerStatefulWidget {
  const MuscleHeatmapShareSheet({
    required this.workoutTitle,
    required this.discipline,
    required this.completedSets,
    required this.totalVolumeKg,
    required this.prCount,
    required this.heatmap,
    super.key,
  });

  final String workoutTitle;
  final String discipline;
  final int completedSets;
  final double totalVolumeKg;
  final int prCount;
  final MuscleHeatmapResult heatmap;

  @override
  ConsumerState<MuscleHeatmapShareSheet> createState() =>
      _MuscleHeatmapShareSheetState();
}

class _MuscleHeatmapShareSheetState
    extends ConsumerState<MuscleHeatmapShareSheet> {
  final GlobalKey _boundaryKey = GlobalKey();
  ShareCardStyle _style = ShareCardStyle.solidDark;
  bool _isExporting = false;
  String? _statusMessage;

  Future<void> _exportAndShare() async {
    setState(() {
      _isExporting = true;
      _statusMessage = null;
    });
    try {
      final exporter = ref.read(shareCardExporterProvider);
      final bytes = await exporter.capturePng(_boundaryKey);
      final suffix = _style == ShareCardStyle.solidDark ? 'card' : 'sticker';
      final fileName = 'kinetic_muscle_heatmap_$suffix.png';
      final unit = ref.read(weightUnitProvider);
      await exporter.sharePng(
        pngBytes: bytes,
        fileName: fileName,
        text:
            '${widget.workoutTitle} · '
            '${UnitConverter.formatVolume(widget.totalVolumeKg, unit)} · '
            '${widget.completedSets} sets #KineticPerformance',
      );
      if (mounted) {
        setState(
          () => _statusMessage =
              'Exported high-res PNG (${(bytes.length / 1024).toStringAsFixed(1)} KB)',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = 'Export failed: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final accentPreset = ref.watch(accentPresetProvider);
    final unit = ref.watch(weightUnitProvider);
    final isTransparent = _style == ShareCardStyle.transparentSticker;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.hairline,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const SignalTag(label: 'Muscle Heatmap Share'),
                const Spacer(),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: colors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Toggle: Solid Dark Card vs Transparent Sticker Overlay
            Row(
              children: [
                Expanded(
                  child: _ModePill(
                    key: const Key('share_mode_solid'),
                    label: 'Solid Dark Card',
                    selected: !isTransparent,
                    onTap: () =>
                        setState(() => _style = ShareCardStyle.solidDark),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ModePill(
                    key: const Key('share_mode_sticker'),
                    label: 'Transparent Sticker',
                    selected: isTransparent,
                    onTap: () => setState(
                      () => _style = ShareCardStyle.transparentSticker,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Checkerboard preview backdrop sits OUTSIDE RepaintBoundary so the
            // captured PNG preserves true alpha transparency in sticker mode!
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: CustomPaint(
                painter: isTransparent ? _CheckerboardPainter() : null,
                child: RepaintBoundary(
                  key: _boundaryKey,
                  child: _SharePosterBody(
                    workoutTitle: widget.workoutTitle,
                    discipline: widget.discipline,
                    completedSets: widget.completedSets,
                    totalVolumeKg: widget.totalVolumeKg,
                    unit: unit,
                    prCount: widget.prCount,
                    heatmap: widget.heatmap,
                    accentPreset: accentPreset,
                    transparentMode: isTransparent,
                  ),
                ),
              ),
            ),
            if (_statusMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _statusMessage!,
                key: const Key('share_export_status'),
                style: textTheme.bodySmall?.copyWith(color: colors.accent),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('export_share_png_button'),
                onPressed: _isExporting ? null : _exportAndShare,
                icon: const Icon(Icons.ios_share_rounded, size: 18),
                label: Text(
                  _isExporting
                      ? 'Rendering High-Res PNG...'
                      : (isTransparent
                            ? 'Export Transparent Sticker PNG'
                            : 'Export Solid Dark Card PNG'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SharePosterBody extends StatelessWidget {
  const _SharePosterBody({
    required this.workoutTitle,
    required this.discipline,
    required this.completedSets,
    required this.totalVolumeKg,
    required this.unit,
    required this.prCount,
    required this.heatmap,
    required this.accentPreset,
    required this.transparentMode,
  });

  final String workoutTitle;
  final String discipline;
  final int completedSets;
  final double totalVolumeKg;
  final WeightUnit unit;
  final int prCount;
  final MuscleHeatmapResult heatmap;
  final AccentPreset accentPreset;
  final bool transparentMode;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accent = accentPreset.darkColor;
    final onAccent = accent.computeLuminance() > 0.42
        ? const Color(0xFF0A0A0A)
        : const Color(0xFFFFFFFF);

    return Container(
      key: Key(
        transparentMode
            ? 'share_poster_transparent'
            : 'share_poster_solid_dark',
      ),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: transparentMode ? Colors.transparent : const Color(0xFF0A0A0A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: transparentMode
              ? const Color(0x55FFFFFF)
              : const Color(0xFF2A2C2A),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  discipline.toUpperCase(),
                  style: textTheme.labelSmall?.copyWith(
                    color: onAccent,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              if (prCount > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF161716),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: accent),
                  ),
                  child: Text(
                    '$prCount NEW PR',
                    style: textTheme.labelSmall?.copyWith(color: accent),
                  ),
                ),
              ],
              const Spacer(),
              Text(
                'KINETIC',
                style: textTheme.labelSmall?.copyWith(
                  color: const Color(0xFFFFFFFF),
                  letterSpacing: 1.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            workoutTitle.toUpperCase(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.headlineMedium?.copyWith(
              color: const Color(0xFFFFFFFF),
            ),
          ),
          const SizedBox(height: 12),
          BodySilhouetteSvg(
            heatmap: heatmap,
            transparentMode: transparentMode,
            accentPresetOverride: accentPreset,
          ),
          const SizedBox(height: 14),
          Container(
            height: 1,
            color: transparentMode
                ? const Color(0x55FFFFFF)
                : const Color(0xFF2A2C2A),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _PosterStat(
                label: 'VOLUME',
                value: UnitConverter.formatVolume(
                  totalVolumeKg,
                  unit,
                ).toUpperCase(),
              ),
              _PosterStat(label: 'SETS', value: '$completedSets'),
              _PosterStat(
                label: 'PEAK FOCUS',
                value: heatmap.topMuscles.isEmpty
                    ? 'FULL BODY'
                    : heatmap.topMuscles.first.region.label.toUpperCase(),
                accentColor: accent,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PosterStat extends StatelessWidget {
  const _PosterStat({
    required this.label,
    required this.value,
    this.accentColor,
  });

  final String label;
  final String value;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: const Color(0xFF8E928E),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall?.copyWith(
              color: accentColor ?? const Color(0xFFFFFFFF),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? colors.accent : colors.muted,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? colors.accent : colors.hairline),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            style: textTheme.labelSmall?.copyWith(
              color: selected ? colors.onAccent : colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckerboardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const cell = 12.0;
    final light = Paint()..color = const Color(0xFF3A3D3A);
    final dark = Paint()..color = const Color(0xFF232523);

    for (double y = 0; y < size.height; y += cell) {
      for (double x = 0; x < size.width; x += cell) {
        final isEven = (((x / cell).floor() + (y / cell).floor()) % 2) == 0;
        canvas.drawRect(Rect.fromLTWH(x, y, cell, cell), isEven ? light : dark);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
