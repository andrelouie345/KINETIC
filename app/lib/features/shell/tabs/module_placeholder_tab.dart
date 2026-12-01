import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/editorial_primitives.dart';

/// Minimal Kinetic Editorial placeholder shell for Phase 2–4 feature tabs.
class ModulePlaceholderTab extends StatelessWidget {
  const ModulePlaceholderTab({
    required this.sectionIndex,
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.capabilities,
    super.key,
  });

  final String sectionIndex;
  final String tag;
  final String title;
  final String subtitle;
  final List<String> capabilities;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: SignalTag(label: tag),
        ),
        const SizedBox(height: 16),
        Text(title, style: textTheme.displaySmall),
        const SizedBox(height: 10),
        Text(
          subtitle,
          style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 28),
        TechnicalCalloutLine(
          index: sectionIndex,
          label: 'Schema Ready',
          trailing: 'Queued',
        ),
        const SizedBox(height: 14),
        EditorialCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < capabilities.length; i++) ...[
                if (i > 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(),
                  ),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: colors.accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(capabilities[i], style: textTheme.bodyMedium),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
