import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_config.dart';
import '../../core/theme/accent_presets.dart';

enum AuthStatus { offlineGuest, unauthenticated, authenticated }

@immutable
class AuthSnapshot {
  const AuthSnapshot({
    required this.status,
    required this.isCloudConfigured,
    this.user,
  });

  const AuthSnapshot.offlineGuest()
    : status = AuthStatus.offlineGuest,
      isCloudConfigured = false,
      user = null;

  final AuthStatus status;
  final bool isCloudConfigured;
  final User? user;

  String? get email => user?.email;

  String get displayLabel {
    switch (status) {
      case AuthStatus.authenticated:
        final metadataName = user?.userMetadata?['display_name'];
        if (metadataName is String && metadataName.trim().isNotEmpty) {
          return metadataName.trim();
        }
        return user?.email?.split('@').first ?? 'Athlete';
      case AuthStatus.unauthenticated:
        return 'Sign In';
      case AuthStatus.offlineGuest:
        return 'Local Mode';
    }
  }
}

class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient? _client;

  bool get isCloudConfigured => _client != null;

  AuthSnapshot get currentSnapshot {
    final client = _client;
    if (client == null) {
      return const AuthSnapshot.offlineGuest();
    }
    final user = client.auth.currentUser;
    return AuthSnapshot(
      status: user == null
          ? AuthStatus.unauthenticated
          : AuthStatus.authenticated,
      isCloudConfigured: true,
      user: user,
    );
  }

  Stream<AuthSnapshot> watchAuthState() async* {
    yield currentSnapshot;
    final client = _client;
    if (client == null) {
      return;
    }

    await for (final event in client.auth.onAuthStateChange) {
      final user = event.session?.user;
      yield AuthSnapshot(
        status: user == null
            ? AuthStatus.unauthenticated
            : AuthStatus.authenticated,
        isCloudConfigured: true,
        user: user,
      );
    }
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final client = _requireClient();
    await client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final client = _requireClient();
    return client.auth.signUp(
      email: email.trim(),
      password: password,
      data: displayName != null && displayName.trim().isNotEmpty
          ? <String, dynamic>{'display_name': displayName.trim()}
          : null,
    );
  }

  static const String mobileOAuthRedirectUrl =
      'io.kinetic.athleticperformance://login-callback';

  Future<void> signInWithGoogle() async {
    final client = _requireClient();
    await client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb ? null : mobileOAuthRedirectUrl,
    );
  }

  Future<void> signInWithApple() async {
    final client = _requireClient();
    await client.auth.signInWithOAuth(
      OAuthProvider.apple,
      redirectTo: kIsWeb ? null : mobileOAuthRedirectUrl,
    );
  }

  Future<void> signOut() async {
    final client = _client;
    if (client == null) return;
    await client.auth.signOut();
  }

  /// Syncs the user's selected theme preference to `public.profiles` when signed in.
  Future<void> syncThemePreference(ThemeMode mode) async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return;

    final value = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };

    try {
      await client
          .from('profiles')
          .update(<String, dynamic>{'theme_preference': value})
          .eq('id', user.id);
    } catch (_) {
      // Offline or transient network failures are tolerated; Drift remains authoritative locally.
    }
  }

  /// Syncs the selected accent preset key & hex to `public.profiles` when signed in.
  Future<void> syncAccentPreset(AccentPreset preset) async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return;

    try {
      await client
          .from('profiles')
          .update(<String, dynamic>{
            'accent_preset_key': preset.keyName,
            'accent_color_hex': preset.darkHex,
          })
          .eq('id', user.id);
    } catch (_) {
      // Offline failures are tolerated; Drift LocalPreferences remains authoritative.
    }
  }

  SupabaseClient _requireClient() {
    final client = _client;
    if (client == null) {
      throw StateError('Cloud authentication is unavailable in offline mode.');
    }
    return client;
  }
}

final supabaseClientProvider = Provider<SupabaseClient?>((ref) {
  return SupabaseConfig.clientOrNull;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseClientProvider));
});

final authSnapshotProvider = StreamProvider<AuthSnapshot>((ref) {
  return ref.watch(authRepositoryProvider).watchAuthState();
});
