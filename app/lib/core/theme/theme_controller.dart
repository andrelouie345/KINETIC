import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/auth_repository.dart';
import '../database/database_provider.dart';
import 'accent_presets.dart';

const String _themePreferenceKey = 'theme_preference';
const String _accentPresetPrefKey = 'accent_preset_key';
const String _accentColorKey = 'accent_color_hex';

/// Controls Dark (default Obsidian) vs Light (Concrete) theme mode with
/// instant offline persistence in Drift and best-effort Supabase profile sync.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  bool _hasUserOverride = false;

  @override
  ThemeMode build() {
    unawaited(_hydrateFromLocalCache());
    return ThemeMode.dark;
  }

  Future<void> _hydrateFromLocalCache() async {
    final db = ref.read(appDatabaseProvider);
    final saved = await db.getPreference(_themePreferenceKey);
    if (_hasUserOverride || saved == null) return;

    final parsed = switch (saved) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
    if (state != parsed) {
      state = parsed;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _hasUserOverride = true;
    state = mode;

    final serialized = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };

    await ref
        .read(appDatabaseProvider)
        .setPreference(_themePreferenceKey, serialized);
    unawaited(ref.read(authRepositoryProvider).syncThemePreference(mode));
  }

  Future<void> toggle() {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    return setThemeMode(next);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// Reactive dynamic accent color preset persisted in Drift `LocalPreferences`
/// and synced to `public.profiles.accent_preset_key` when authenticated.
class AccentPresetNotifier extends Notifier<AccentPreset> {
  bool _hasUserOverride = false;

  @override
  AccentPreset build() {
    unawaited(_hydrateFromLocalCache());
    return AccentPreset.signalGreen;
  }

  Future<void> _hydrateFromLocalCache() async {
    final saved = await ref
        .read(appDatabaseProvider)
        .getPreference(_accentPresetPrefKey);
    if (_hasUserOverride || saved == null || saved.isEmpty) return;

    final preset = AccentPreset.fromKey(saved);
    if (state != preset) {
      state = preset;
    }
  }

  Future<void> selectPreset(AccentPreset preset) async {
    _hasUserOverride = true;
    state = preset;

    final db = ref.read(appDatabaseProvider);
    await db.setPreference(_accentPresetPrefKey, preset.keyName);
    await db.setPreference(_accentColorKey, preset.darkHex);
    unawaited(ref.read(authRepositoryProvider).syncAccentPreset(preset));
  }
}

final accentPresetProvider =
    NotifierProvider<AccentPresetNotifier, AccentPreset>(
      AccentPresetNotifier.new,
    );

/// Optional custom color override for advanced runtime styling.
class AccentColorNotifier extends Notifier<Color?> {
  @override
  Color? build() => null;

  void setAccent(Color? color) {
    state = color;
  }
}

final accentColorProvider = NotifierProvider<AccentColorNotifier, Color?>(
  AccentColorNotifier.new,
);
