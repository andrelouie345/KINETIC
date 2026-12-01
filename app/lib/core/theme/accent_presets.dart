import 'package:flutter/material.dart';

/// Curated secondary accent color presets that preserve the 85% Monochrome
/// Obsidian (Dark) / Concrete (Light) design system while giving athletes
/// full reactive personalization across UI chrome, charts, and Muscle Heatmaps.
enum AccentPreset {
  signalGreen(
    keyName: 'signal_green',
    label: 'Signal Green',
    tagline: 'Kinetic editorial default',
    darkColor: Color(0xFF00E676),
    lightColor: Color(0xFF00A854),
    rampMid: Color(0xFF00A854),
    rampLow: Color(0xFF0E4B2B),
  ),
  kineticOrange(
    keyName: 'kinetic_orange',
    label: 'Kinetic Orange',
    tagline: 'High-visibility track heat',
    darkColor: Color(0xFFFF6D00),
    lightColor: Color(0xFFD84315),
    rampMid: Color(0xFFE65100),
    rampLow: Color(0xFF522007),
  ),
  electricBlue(
    keyName: 'electric_blue',
    label: 'Electric Blue',
    tagline: 'Precision telemetry pulse',
    darkColor: Color(0xFF2979FF),
    lightColor: Color(0xFF1565C0),
    rampMid: Color(0xFF1E62D0),
    rampLow: Color(0xFF0B2757),
  ),
  crimson(
    keyName: 'crimson',
    label: 'Crimson',
    tagline: 'Combat & max-effort intensity',
    darkColor: Color(0xFFFF1744),
    lightColor: Color(0xFFC62828),
    rampMid: Color(0xFFD50032),
    rampLow: Color(0xFF4F0B19),
  );

  const AccentPreset({
    required this.keyName,
    required this.label,
    required this.tagline,
    required this.darkColor,
    required this.lightColor,
    required this.rampMid,
    required this.rampLow,
  });

  final String keyName;
  final String label;
  final String tagline;
  final Color darkColor;
  final Color lightColor;
  final Color rampMid;
  final Color rampLow;

  String get darkHex =>
      '#${darkColor.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

  String get lightHex =>
      '#${lightColor.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

  Color colorForBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? darkColor : lightColor;

  static AccentPreset fromKey(String? raw) {
    if (raw == null || raw.isEmpty) return AccentPreset.signalGreen;
    return AccentPreset.values.firstWhere(
      (preset) => preset.keyName == raw,
      orElse: () => AccentPreset.signalGreen,
    );
  }
}
