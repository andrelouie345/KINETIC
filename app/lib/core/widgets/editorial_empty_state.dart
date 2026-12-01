import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'editorial_primitives.dart';

/// Reusable Kinetic Editorial empty state for first-time users with a single
/// high-contrast dynamic accent CTA button.
class EditorialEmptyState extends StatelessWidget {
  const EditorialEmptyState({
    required this.tag,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onCtaPressed,
    this.ctaKey,
    super.key,
  });

  final String tag;
  final IconData icon;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final VoidCallback onCtaPressed;
  final Key? ctaKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return EditorialCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SignalTag(label: tag, muted: true),
              const Spacer(),
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.canvas,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.hairline),
                ),
                child: Icon(icon, size: 17, color: colors.accent),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(title, style: textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: ctaKey,
              onPressed: onCtaPressed,
              child: Text(ctaLabel),
            ),
          ),
        ],
      ),
    );
  }
}
