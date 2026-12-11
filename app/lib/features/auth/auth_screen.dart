import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/sync/offline_sync_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/editorial_primitives.dart';
import '../onboarding/presentation/onboarding_screen.dart';
import '../profile/application/user_profile_provider.dart';
import 'auth_repository.dart';

/// Full-screen Kinetic Editorial Authentication view wired to `supabase_flutter`
/// with Email/Password, Google OAuth, Apple OAuth, and offline guest fallback.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({
    this.initialSignUp = false,
    this.proceedToOnboarding = false,
    super.key,
  });

  final bool initialSignUp;
  final bool proceedToOnboarding;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  late bool _isSignUp;
  bool _isSubmitting = false;
  String? _statusMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _isSignUp = widget.initialSignUp;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  bool _handledAuthRedirect = false;

  Future<void> _onAuthSuccess() async {
    if (!mounted || _handledAuthRedirect) return;
    _handledAuthRedirect = true;
    final profile = ref.read(userProfileProvider);
    if (widget.proceedToOnboarding && !profile.onboardingCompleted) {
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const OnboardingScreen()),
      );
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _submitEmail() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSubmitting = true;
      _statusMessage = null;
      _isError = false;
    });

    try {
      final repo = ref.read(authRepositoryProvider);
      if (!repo.isCloudConfigured) {
        setState(() {
          _isError = false;
          _statusMessage = 'Cloud sign-in is unavailable in local Guest mode. Continue as Guest to start training right away.';
        });
        return;
      }

      if (_isSignUp) {
        final response = await repo.signUpWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
          displayName: _nameController.text,
        );
        if (response.session == null) {
          if (mounted) {
            setState(() {
              _isSignUp = false;
              _isError = false;
              _statusMessage = 'Account created! Check your email inbox to confirm your address, then tap Sign In below to sync.';
            });
          }
          return;
        }
      } else {
        await repo.signInWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
        );
      }
      await ref
          .read(syncQueueProvider.notifier)
          .syncNow(scheduleRetryOnFailure: false);
      await _onAuthSuccess();
    } on AuthException catch (e) {
      if (mounted) {
        setState(() {
          _isError = true;
          _statusMessage = e.message;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isError = true;
          _statusMessage = e.toString();
        });
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _handleOAuth(
    String providerName,
    Future<void> Function() action,
  ) async {
    setState(() {
      _isSubmitting = true;
      _statusMessage = null;
      _isError = false;
    });

    try {
      final repo = ref.read(authRepositoryProvider);
      if (!repo.isCloudConfigured) {
        setState(() {
          _isError = false;
          _statusMessage =
              '$providerName sign-in is unavailable in local Guest mode. Tap "Continue as Guest" below to train now.';
        });
        return;
      }
      await action();
      if (repo.currentSnapshot.status == AuthStatus.authenticated) {
        await ref
            .read(syncQueueProvider.notifier)
            .syncNow(scheduleRetryOnFailure: false);
        await _onAuthSuccess();
      } else if (mounted) {
        setState(() {
          _isError = false;
          _statusMessage =
              'Finish signing in with $providerName in your browser to return and sync.';
        });
      }
    } on AuthException catch (e) {
      if (mounted) {
        setState(() {
          _isError = true;
          _statusMessage = e.message;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isError = true;
          _statusMessage = e.toString();
        });
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<AuthSnapshot>>(authSnapshotProvider, (prev, next) {
      final snapshot = next.asData?.value;
      if (snapshot?.status == AuthStatus.authenticated &&
          prev?.asData?.value.status != AuthStatus.authenticated) {
        ref
            .read(syncQueueProvider.notifier)
            .syncNow(scheduleRetryOnFailure: false)
            .then((_) => _onAuthSuccess());
      }
    });

    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final repo = ref.watch(authRepositoryProvider);

    return Scaffold(
      key: const Key('auth_screen'),
      appBar: AppBar(
        title: Text(_isSignUp ? 'Create Account' : 'Sign In'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: colors.hairline),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
          children: [
            Row(
              children: [
                SignalTag(
                  label: repo.isCloudConfigured
                      ? 'Cloud Sync Enabled'
                      : 'Guest Mode',
                  muted: !repo.isCloudConfigured,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              _isSignUp ? 'JOIN\nKINETIC' : 'WELCOME\nBACK',
              style: textTheme.displaySmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Sync workouts, PR history, skill trees, and meal photos across '
              'devices with strict row-level security.',
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 22),

            // Social OAuth Buttons (Google + Apple)
            const TechnicalCalloutLine(
              index: '01',
              label: 'Single Sign-On',
              trailing: 'OAuth 2.0',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('auth_google_button'),
                    onPressed: _isSubmitting
                        ? null
                        : () => _handleOAuth(
                            'Google',
                            ref.read(authRepositoryProvider).signInWithGoogle,
                          ),
                    icon: const Icon(Icons.g_mobiledata_rounded, size: 22),
                    label: const Text('Google'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('auth_apple_button'),
                    onPressed: _isSubmitting
                        ? null
                        : () => _handleOAuth(
                            'Apple',
                            ref.read(authRepositoryProvider).signInWithApple,
                          ),
                    icon: const Icon(Icons.apple_rounded, size: 20),
                    label: const Text('Apple'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Email & Password Form
            const TechnicalCalloutLine(
              index: '02',
              label: 'Email & Password',
              trailing: 'Direct',
            ),
            const SizedBox(height: 12),
            EditorialCard(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_isSignUp) ...[
                      TextFormField(
                        key: const Key('auth_name_input'),
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Athlete Name',
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      key: const Key('auth_email_input'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email Address',
                      ),
                      validator: (value) {
                        if (value == null || !value.contains('@')) {
                          return 'Enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('auth_password_input'),
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Password'),
                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    if (_statusMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _statusMessage!,
                        key: const Key('auth_status_message'),
                        style: textTheme.bodySmall?.copyWith(
                          color: _isError ? colors.danger : colors.accent,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const Key('auth_submit_button'),
                        onPressed: _isSubmitting ? null : _submitEmail,
                        child: Text(
                          _isSubmitting
                              ? 'Authenticating...'
                              : (_isSignUp ? 'Create Account' : 'Sign In'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(
                        key: const Key('auth_toggle_mode_button'),
                        onPressed: _isSubmitting
                            ? null
                            : () => setState(() {
                                _isSignUp = !_isSignUp;
                                _statusMessage = null;
                              }),
                        child: Text(
                          _isSignUp
                              ? 'Already have an account? Sign In'
                              : 'Need an account? Sign Up',
                          style: textTheme.labelMedium?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                key: const Key('auth_continue_guest_button'),
                onPressed: _isSubmitting ? null : _onAuthSuccess,
                child: Text(
                  'Continue Offline (Guest)',
                  style: textTheme.labelLarge?.copyWith(color: colors.accent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
