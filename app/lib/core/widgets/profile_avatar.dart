import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shared circular athlete profile avatar supporting device-picked base64 data
/// URIs (`data:image/...`), HTTPS URLs (`CachedNetworkImage`), and uppercase
/// initials fallback across both the AppBar header and Settings Hub.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    required this.initials,
    this.avatarUrl,
    this.size = 34,
    this.borderWidth = 1.5,
    this.showAccentBorder = true,
    this.grayscale = false,
    super.key,
  });

  final String initials;
  final String? avatarUrl;
  final double size;
  final double borderWidth;
  final bool showAccentBorder;
  final bool grayscale;

  static const List<double> _grayscaleMatrix = <double>[
    0.2126, 0.7152, 0.0722, 0, -6, //
    0.2126, 0.7152, 0.0722, 0, -6, //
    0.2126, 0.7152, 0.0722, 0, -6, //
    0, 0, 0, 1, 0, //
  ];

  Uint8List? _tryDecodeDataUri(String raw) {
    if (!raw.startsWith('data:image/')) return null;
    try {
      return UriData.parse(raw).contentAsBytes();
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final cleaned = avatarUrl?.trim();

    Widget fallback() => Center(
      child: Text(
        initials,
        style: (size >= 52 ? textTheme.titleLarge : textTheme.labelSmall)
            ?.copyWith(
              color: size >= 52 ? colors.accent : colors.textPrimary,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
      ),
    );

    Widget content = fallback();
    if (cleaned != null && cleaned.isNotEmpty) {
      final memoryBytes = _tryDecodeDataUri(cleaned);
      if (memoryBytes != null && memoryBytes.isNotEmpty) {
        content = Image.memory(
          memoryBytes,
          fit: BoxFit.cover,
          width: size,
          height: size,
          errorBuilder: (_, _, _) => fallback(),
        );
      } else if (cleaned.startsWith('http://') ||
          cleaned.startsWith('https://')) {
        content = CachedNetworkImage(
          imageUrl: cleaned,
          fit: BoxFit.cover,
          width: size,
          height: size,
          alignment: const Alignment(0, -0.25),
          memCacheWidth: 256,
          placeholder: (_, _) => fallback(),
          errorWidget: (_, _, _) => fallback(),
        );
      }
      if (grayscale) {
        content = ColorFiltered(
          colorFilter: const ColorFilter.matrix(_grayscaleMatrix),
          child: content,
        );
      }
    }

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: size >= 52 ? colors.canvas : colors.surface,
        shape: BoxShape.circle,
        border: showAccentBorder
            ? Border.all(color: colors.accent, width: borderWidth)
            : Border.all(color: colors.hairline),
      ),
      child: content,
    );
  }
}
