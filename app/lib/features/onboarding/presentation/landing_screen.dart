import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/editorial_primitives.dart';
import '../../auth/auth_screen.dart';
import 'onboarding_screen.dart';

/// Full-bleed B&W Kinetic Editorial Landing Screen with tight-tracked display
/// typography, Signal Green "Get Started" CTA, "Sign In" button, and an
/// immediate "Continue Offline (Guest)" entry path.
class LandingScreen extends ConsumerWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      key: const Key('landing_screen'),
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-bleed high-contrast B&W kinetic editorial geometry backdrop
          const _KineticMonochromeBackdrop(),

          // Gradient scrim ensuring crisp editorial text contrast
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.45, 0.82, 1.0],
                colors: [
                  Color(0x550A0A0A),
                  Color(0x660A0A0A),
                  Color(0xE80A0A0A),
                  Color(0xFF0A0A0A),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top editorial brand mark
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: colors.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'KINETIC',
                        style: textTheme.titleMedium?.copyWith(
                          color: const Color(0xFFFFFFFF),
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.2,
                        ),
                      ),
                      const Spacer(),
                      const SignalTag(label: 'Offline-First', muted: true),
                    ],
                  ),
                  const Spacer(),

                  // High-impact tight-tracked editorial headline
                  const SignalTag(label: 'Athletic Performance'),
                  const SizedBox(height: 16),
                  Text(
                    'TRAIN\nWITHOUT\nLIMITS.',
                    key: const Key('landing_headline'),
                    style: textTheme.displayLarge?.copyWith(
                      fontSize: 48,
                      height: 0.96,
                      letterSpacing: -2.0,
                      color: const Color(0xFFFFFFFF),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Goal-based sessions, offline Drift gym player, smart macro '
                    'fueling, skill trees, and muscle heatmaps — engineered for '
                    'real athletes.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFFB7BCB7),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Primary Signal Green CTA: Get Started -> 3-Step Onboarding
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('landing_get_started_button'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const OnboardingScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: const Text('Get Started'),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Secondary Sign In button -> Supabase Email + Google/Apple Auth
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      key: const Key('landing_sign_in_button'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFFFFFFF),
                        side: const BorderSide(color: Color(0xFF3E423E)),
                      ),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const AuthScreen(proceedToOnboarding: true),
                        ),
                      ),
                      child: const Text('Sign In'),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Tertiary Offline Guest Option
                  Center(
                    child: TextButton(
                      key: const Key('landing_guest_button'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const OnboardingScreen(),
                        ),
                      ),
                      child: Text(
                        'Continue Offline (Guest)',
                        style: textTheme.labelLarge?.copyWith(
                          color: const Color(0xFFA0A5A0),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KineticMonochromeBackdrop extends StatelessWidget {
  const _KineticMonochromeBackdrop();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0.35, -0.45),
          radius: 1.15,
          colors: [Color(0xFF363A36), Color(0xFF191B19), Color(0xFF0A0A0A)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _EditorialLandingPainter()),
          const Positioned(
            right: -18,
            top: 90,
            child: IgnorePointer(
              child: Text(
                '01',
                style: TextStyle(
                  fontSize: 220,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -14,
                  height: 0.9,
                  color: Color(0x16FFFFFF),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorialLandingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0x18FFFFFF)
      ..strokeWidth = 1;

    for (double x = 28; x < size.width; x += 48) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 28; y < size.height; y += 48) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Minimalist kinetic vector silhouette arc
    final arcPaint = Paint()
      ..color = const Color(0x28FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.28),
      size.width * 0.42,
      arcPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.12, size.height * 0.56),
      Offset(size.width * 0.88, size.height * 0.16),
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
