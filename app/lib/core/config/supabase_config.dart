import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Environment configuration for Supabase.
///
/// Provide values via `--dart-define=SUPABASE_URL=...` and
/// `--dart-define=SUPABASE_ANON_KEY=...` to override the project defaults.
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://tusszzvrsazbxfedpmbr.supabase.co',
  );
  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_emqwxPlEmFS-PAqXD9OPpQ_kCVdr1vA',
  );

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  static SupabaseClient? get clientOrNull =>
      _initialized ? Supabase.instance.client : null;

  /// Initializes Supabase if credentials were provided at build/run time.
  static Future<bool> initializeIfConfigured() async {
    if (!isConfigured) {
      debugPrint(
        '[SupabaseConfig] SUPABASE_URL / SUPABASE_ANON_KEY not provided; '
        'running in offline-first local mode.',
      );
      return false;
    }
    if (_initialized) {
      return true;
    }

    await Supabase.initialize(url: url, publishableKey: anonKey);
    _initialized = true;
    return true;
  }
}
