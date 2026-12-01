import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Solid Signal Green editorial tag with high-contrast uppercase typography.
class SignalTag extends StatelessWidget {
  const SignalTag({required this.label, super.key, this.muted = false});

  final String label;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: muted ? colors.muted : colors.accent,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label.toUpperCase(),
        style: textTheme.labelSmall?.copyWith(
          color: muted ? colors.textPrimary : colors.onAccent,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

/// Thin technical callout rule separating editorial blocks.
class TechnicalCalloutLine extends StatelessWidget {
  const TechnicalCalloutLine({
    required this.index,
    required this.label,
    super.key,
    this.trailing,
  });

  final String index;
  final String label;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Text(
          index,
          style: textTheme.labelSmall?.copyWith(color: colors.accent),
        ),
        const SizedBox(width: 8),
        Flexible(
          flex: 3,
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Container(height: 1, color: colors.hairline)),
        if (trailing != null) ...[
          const SizedBox(width: 10),
          Flexible(
            flex: 2,
            child: Text(
              trailing!.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: textTheme.labelSmall,
            ),
          ),
        ],
      ],
    );
  }
}

/// Monochrome surface card with 1px hairline border and subtle technical chrome.
class EditorialCard extends StatelessWidget {
  const EditorialCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.hairline),
      ),
      child: child,
    );
  }
}
